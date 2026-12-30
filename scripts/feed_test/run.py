"""Run an isolated iOS feed model against local HTTP media with byte ranges."""
from pathlib import Path
import base64, sys, json, platform, plistlib, re, subprocess, tempfile, threading, time, uuid
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

here = Path(__file__).resolve().parent
fixtures = {k:base64.b64decode(v) for k,v in json.loads((here / "media.json").read_text()).items()}

class Handler(BaseHTTPRequestHandler):
    def do_HEAD(self):
        self.serve(False)
    def do_GET(self):
        self.serve(True)
    def serve(self, body):
        if self.path == '/held.mp4':
            time.sleep(3)
        if self.path == '/slow.mp4':
            time.sleep(1)
        key = self.path.rsplit('.',1)[-1]
        if self.path == '/invalid.mp4':
            key = 'html'
        data = fixtures[key]
        request = re.fullmatch(r'bytes=(\d+)-(\d*)', self.headers.get("Range",""))
        start, end = 0, len(data)-1
        if request:
            start = int(request[1])
            end = min(end, int(request[2] or end))
            if start > end:
                self.send_error(416)
                return
        self.send_response(206 if request else 200)
        if request:
            self.send_header('Content-Range',f'bytes {start}-{end}/{len(data)}')
        self.send_header('Accept-Ranges','bytes')
        self.send_header('Content-Type',{'mp4':'video/mp4','html':'text/html','ts':'video/mp2t','m3u8':'application/vnd.apple.mpegurl'}.get(key,'image/'+key))
        self.send_header('Content-Length',str(end-start+1))
        self.end_headers()
        if body:
            self.wfile.write(data[start:end+1])

def cmd(*args):
    return subprocess.check_output(args, text=True).strip()

def run():
    sim = ('xcrun','simctl')
    devices = json.loads(cmd(*sim,'list','devices','available','-j'))['devices']
    candidates = [(tuple(map(int, key.split('iOS-')[1].split('-'))), d['udid'])
                  for key, group in devices.items() if 'iOS-' in key
                  for d in group if d['name'].startswith('iPhone')]
    version, device = max(candidates)
    print('Simulator iOS', version, flush=True)
    with tempfile.TemporaryDirectory() as folder, ThreadingHTTPServer(('127.0.0.1',0),Handler) as server:
        threading.Thread(target=server.serve_forever,daemon=True).start()
        app = Path(folder)/'FeedProbe.app'
        app.mkdir()
        cmd(sys.executable, str(here.parent / "pricovery_filters.py"), str(app/"PricoveryFilters"), "--fixture")
        # A previous simulator run must never provide startup or website data.
        bundle = 'org.pricovery.qa.feedprobe.b' + uuid.uuid4().hex
        (app/'Info.plist').write_bytes(plistlib.dumps(dict(CFBundleIdentifier=bundle,CFBundleName='FeedProbe',
            CFBundleExecutable='FeedProbe',CFBundlePackageType='APPL',CFBundleVersion='1',CFBundleShortVersionString='1.0',
            UILaunchScreen={},MinimumOSVersion='17.0',NSAppTransportSecurity={'NSAllowsLocalNetworking':True})))
        source = (here.parents[1]/'Palladium/Views/ContentView.swift').read_text()
        probe = Path(folder)/'Probe.swift'
        probe.write_text((here/'Probe.swift').read_text().replace('PROBEPORT',str(server.server_port))+'\n'+source[source.index('struct PricoverySource:'):]+'\n'+('struct TapesDownloadIdentity:'+(here.parents[1]/'Palladium/Models/DownloadQueue.swift').read_text().split('struct TapesDownloadIdentity:',1)[1].split('struct DownloadFileEvidence:',1)[0]))
        sdk = cmd('xcrun','--sdk','iphonesimulator','--show-sdk-path')
        cmd('xcrun','--sdk','iphonesimulator','swiftc','-parse-as-library','-sdk',sdk,'-target',platform.machine()+'-apple-ios17.0-simulator',str(probe),str(here.parents[1]/'Palladium/Models/DiscoveryMemory.swift'),'-o',str(app/'FeedProbe'))
        cmd('codesign','--force','--sign','-',str(app))
        cmd(*sim,'bootstatus',device,'-b')
        cmd(*sim,'install',device,str(app))
        try:
            home = Path(cmd(*sim,'get_app_container',device,bundle,'data'))
            verdict = home/'Documents/verdict'
            verdict.unlink(missing_ok=True)
            error_log = home/'Documents/stderr'
            cmd(*sim,'launch','--stdout='+str(home/'Documents/log'),'--stderr='+str(error_log),device,bundle)
            for _ in range(150):
                if verdict.exists(): break
                if error_log.exists():
                    # Xcode stops the app on a failed Swift precondition. Report
                    # the assertion's line instead of waiting for a lost verdict.
                    crash = re.search(r'Probe\.swift:\d+: (?:Precondition failed|Fatal error|Assertion failed)',
                                      error_log.read_text(errors='replace')[-8192:])
                    if crash:
                        print(crash.group(), flush=True)
                        break
                time.sleep(1)
            log = home/'Documents/log'
            if log.exists(): print(log.read_text()[-4000:])
            if not verdict.exists(): raise RuntimeError("Probe stopped without a verdict")
            print(verdict.read_text())
            if verdict.read_text() != 'PASS': raise RuntimeError("Device model gate failed")
        finally:
            cmd(*sim,'uninstall',device,bundle)
if __name__ == '__main__':
    run()
