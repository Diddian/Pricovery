from pathlib import Path
from http.server import BaseHTTPRequestHandler,ThreadingHTTPServer
import argparse,json,os,subprocess,plistlib,platform,threading,uuid,tempfile,time,re,sys
script_dir=Path(__file__).resolve().parent
source=script_dir.parents[1]
parser=argparse.ArgumentParser(description='Run only on a dedicated Pricovery R6 QA simulator, no personal data.')
parser.add_argument('--device',required=True);parser.add_argument('--output',required=True,type=Path)
args=parser.parse_args();here=args.output.resolve();here.mkdir(parents=True,exist_ok=True)
media=here/'media';media.mkdir(exist_ok=True)
for i in range(1,17):
 if not (media/f'{i}.mp4').exists():
  color=f'0x{20+i*11:02x}{180-i*7:02x}{40+i*9:02x}'
  subprocess.run(['ffmpeg','-hide_banner','-loglevel','error','-y','-f','lavfi','-i',f'color=c={color}:s=144x256:r=8:d=4','-vf',f'drawbox=x={i*5}:y=90:w=30:h=30:color=white:t=fill','-c:v','libx264','-preset','ultrafast','-pix_fmt','yuv420p','-an','-movflags','+faststart',str(media/f'{i}.mp4')],check=True)
class Handler(BaseHTTPRequestHandler):
 def do_HEAD(self):self.serve(False)
 def do_GET(self):self.serve(True)
 def serve(self,body):
  path=media/self.path.strip('/').split('?')[0]
  if path.parent!=media or not path.is_file():self.send_error(404);return
  raw=path.read_bytes();req=re.fullmatch(r'bytes=(\d+)-(\d*)',self.headers.get('Range',''));start=0;end=len(raw)-1
  if req:start=int(req[1]);end=min(end,int(req[2] or end))
  if start>end:self.send_error(416);return
  self.send_response(206 if req else 200)
  if req:self.send_header('Content-Range',f'bytes {start}-{end}/{len(raw)}')
  self.send_header('Content-Type','video/mp4');self.send_header('Accept-Ranges','bytes');self.send_header('Content-Length',str(end-start+1));self.end_headers()
  if body:
   try:self.wfile.write(raw[start:end+1])
   except BrokenPipeError:pass
 def log_message(self,*a):pass

def cmd(*args):return subprocess.check_output(args,text=True).strip()
device=args.device
known=json.loads(cmd('xcrun','simctl','list','devices','available','-j'))['devices']
assert any(d['udid']==device and d['name'].startswith('Pricovery R6 QA') for group in known.values() for d in group),'Refuse non-dedicated simulator'
server=ThreadingHTTPServer(('127.0.0.1',0),Handler);threading.Thread(target=server.serve_forever,daemon=True).start()
bundle='org.pricovery.qa.b18.refill.'+uuid.uuid4().hex;app=here/'Probe.app';app.mkdir(exist_ok=True)
(app/'Info.plist').write_bytes(plistlib.dumps(dict(CFBundleIdentifier=bundle,CFBundleName='Pricovery R6 QA',CFBundleExecutable='Probe',CFBundlePackageType='APPL',CFBundleVersion='1',CFBundleShortVersionString='1.0',UILaunchScreen={},MinimumOSVersion='17.0',NSAppTransportSecurity={'NSAllowsLocalNetworking':True})))
cmd(sys.executable,str(source/'scripts/pricovery_filters.py'),str(app/'PricoveryFilters'),'--fixture')
original=(source/'scripts/feed_test/Probe.swift').read_text().split('    func run() async {',1)[0]
body=(script_dir/'PricoveryB18RefillProbe.swift').read_text().replace('PROBEPORT',str(server.server_port));production=(source/'Palladium/Views/ContentView.swift').read_text();combined=here/'Probe.swift';settings=(source/'Palladium/Views/Tabs/Settings/AdvancedSettingsView.swift').read_text();pref=settings[settings.index('enum PricoveryDebugToastPreference'):settings.index('struct AdvancedSettingsView')];combined.write_text(original+body+'\n'+pref+'\n'+production[production.index('struct PricoverySource:'):])
sdk=cmd('xcrun','--sdk','iphonesimulator','--show-sdk-path');print('Compiling production source + targeted fixture',flush=True)
subprocess.run(['xcrun','--sdk','iphonesimulator','swiftc','-parse-as-library','-sdk',sdk,'-target',platform.machine()+'-apple-ios17.0-simulator',str(combined),str(source/'Palladium/Models/DiscoveryMemory.swift'),'-o',str(app/'Probe')],check=True)
cmd('codesign','--force','--sign','-',str(app));cmd('xcrun','simctl','bootstatus',device,'-b');cmd('xcrun','simctl','install',device,str(app))
try:
 home=Path(cmd('xcrun','simctl','get_app_container',device,bundle,'data'));verdict=home/'Documents/verdict';log=home/'Documents/log';err=home/'Documents/stderr'
 cmd('xcrun','simctl','launch','--stdout='+str(log),'--stderr='+str(err),device,bundle)
 for _ in range(300):
  if verdict.exists():break
  if err.exists() and re.search(r'Probe\.swift:\d+: (?:Precondition failed|Fatal error|Assertion failed)',err.read_text(errors='replace')[-8192:]):break
  time.sleep(1)
 if log.exists():print(log.read_text(errors='replace')[-20000:]);(here/'app.log').write_text(log.read_text(errors='replace'))
 if err.exists():(here/'app-error.log').write_text(err.read_text(errors='replace'))
 message=verdict.read_text() if verdict.exists() else 'FAIL fixture no verdict'
 (here/'verdict.txt').write_text(message);print(message,flush=True)
 if message!='PASS':sys.exit(1)
finally:
 cmd('xcrun','simctl','uninstall',device,bundle)
 server.shutdown()
