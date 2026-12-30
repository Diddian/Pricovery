from pathlib import Path
from http.server import BaseHTTPRequestHandler,ThreadingHTTPServer
import argparse,subprocess,threading,os,shutil,json,re,sys
ap=argparse.ArgumentParser();ap.add_argument('--device',required=True);ap.add_argument('--output',type=Path,required=True);ap.add_argument('--media',type=Path,required=True);ap.add_argument('--derived-data',type=Path);ap.add_argument('--only',action='append',default=[]);ap.add_argument('--baseline-source',type=Path);args=ap.parse_args()
here=Path(__file__).resolve().parent;source=here.parents[2];out=args.output.resolve();out.mkdir(parents=True,exist_ok=True)
def cmd(*a):return subprocess.check_output(a,text=True)
known=json.loads(cmd('xcrun','simctl','list','devices','available','-j'))['devices']
assert any(d['udid']==args.device and d['name'].startswith('Pricovery R6 QA') for group in known.values() for d in group)
media=args.media.resolve()
for i in [1,2]:
 subprocess.run(['ffmpeg','-hide_banner','-loglevel','error','-y','-i',str(media/f'{i}.mp4'),'-frames:v','1',str(media/f'{i}.png')],check=True)
# Media controls fixture: retain original silent MP4; create a known audio-track
# variant without copyrighted content or changing the other native cases.
subprocess.run(['ffmpeg','-hide_banner','-loglevel','error','-y','-i',str(media/'1.mp4'),'-f','lavfi','-i','anullsrc=r=44100:cl=mono','-c:v','copy','-c:a','aac','-shortest',str(media/'1-audio.mp4')],check=True)
requests=[];listings={}
class Handler(BaseHTTPRequestHandler):
 def do_HEAD(self):self.serve(False)
 def do_GET(self):self.serve(True)
 def serve(self,body):
  requests.append(self.path)
  if self.path.startswith('/feed?'):
   listings[self.path]=listings.get(self.path,0)+1
   raw=json.dumps([1,2] if listings[self.path]==1 else [2,1]).encode()
   self.send_response(200);self.send_header('Content-Type','application/json');self.send_header('Content-Length',str(len(raw)));self.end_headers()
   if body:self.wfile.write(raw)
   return
  p=media/self.path.strip('/').split('?')[0]
  if p.parent!=media or not p.is_file():self.send_error(404);return
  raw=p.read_bytes();req=re.fullmatch(r'bytes=(\d+)-(\d*)',self.headers.get('Range',''));start=0;end=len(raw)-1
  if req:start=int(req[1]);end=min(end,int(req[2] or end))
  if start>end:self.send_error(416);return
  self.send_response(206 if req else 200)
  if req:self.send_header('Content-Range',f'bytes {start}-{end}/{len(raw)}')
  self.send_header('Content-Type','image/png' if p.suffix=='.png' else 'video/mp4');self.send_header('Accept-Ranges','bytes');self.send_header('Content-Length',str(end-start+1));self.end_headers()
  if body:
   try:self.wfile.write(raw[start:end+1])
   except BrokenPipeError:pass
 def log_message(self,*a):pass
server=ThreadingHTTPServer(('127.0.0.1',0),Handler);threading.Thread(target=server.serve_forever,daemon=True).start()
prefix=(source/'scripts/feed_test/Probe.swift').read_text().split('@main\nstruct FeedProbe: App')[0]
production=(source/'Palladium/Views/ContentView.swift').read_text()
if args.baseline_source:
 baseline=args.baseline_source.read_text()
else:
 available=subprocess.run(['git','-C',str(source),'show','d77905d:Palladium/Views/ContentView.swift'],capture_output=True,text=True)
 baseline=available.stdout if available.returncode==0 else None
if baseline:
 a=baseline.index('@MainActor\nprivate struct PricoveryFeedReview: View');b=baseline.index('@MainActor\nprivate struct PricoveryBrowserView:',a)
 baselineReview=baseline[a:b].replace('struct PricoveryFeedReview:','struct BaselineFeedReview:')
 a=baseline.index('    func activate(_ id:');b=baseline.index('    private func prepareImage(',a)
 baselineActivate=baseline[a:b].replace('func activate(','func fixtureActivateBaseline(',1)
else:
 print('Build 15 source unavailable. Running the current source cases without the historical comparison.',flush=True)
 baselineReview=''
 baselineActivate='    func fixtureActivateBaseline(_ id:String?) { fatalError("Historical source unavailable") }'
transition=(here/'TransitionFixture.swift').read_text().replace('for baseline in [true,false]', 'for baseline in [false]' if not baseline else 'for baseline in [true,false]')+'\n@MainActor private extension PricoveryFeedModel {\n'+baselineActivate+'\n func fixtureSetTransitionEnabled() { enabled=true;replaying=true;mute=true }\n}'
fixture=(here/'Fixture.swift').read_text()
if not baseline:
 start=fixture.index('                    BaselineFeedReview(')
 end=fixture.index('\n                } else {',start)
 fixture=fixture[:start]+'                    Text("Historical source unavailable")'+fixture[end:]
a=production.index('    private func captureBackSnapshot()');b=production.index('    var body: some View',a)
context=(here/'ContextFixture.swift').read_text().replace('    // ROOT_CONTEXT_METHODS',production[a:b])
advanced='\nextension Bundle { static var app:Bundle { .main } }\n'+'\n'.join((source/p).read_text() for p in ['Palladium/Views/Tabs/Settings/AdvancedSettingsView.swift','Palladium/Models/JavaScriptRuntime.swift','Palladium/Models/YouTubePatchMode.swift'])
extras='\n'.join((here/p).read_text() for p in ['RefillFixture.swift','MediaFixture.swift','ListFixture.swift','Hot18Fixture.swift'])
identity='struct TapesDownloadIdentity:'+(source/'Palladium/Models/DownloadQueue.swift').read_text().split('struct TapesDownloadIdentity:',1)[1].split('struct DownloadFileEvidence:',1)[0]
(out/'Probe.swift').write_text(prefix+fixture.replace('PROBEPORT',str(server.server_port))+'\n'+production[production.index('struct PricoverySource:'):]+ '\n'+(source/'Palladium/Models/DiscoveryMemory.swift').read_text()+'\n'+baselineReview+'\n'+transition+'\n'+context+'\n'+advanced+'\n'+extras+'\n'+identity)
for p in ['PairUITests.swift','project.yml']:shutil.copy2(here/p,out/p)
if not baseline:
 tests=(out/'PairUITests.swift').read_text()
 start=tests.index('    func testBaselineDirectTeach()')
 end=tests.index('    func testTeachPairsAndUndo()',start)
 (out/'PairUITests.swift').write_text(tests[:start]+tests[end:])
 if 'testBaselineDirectTeach' in args.only: ap.error('Historical test requires --baseline-source')

subprocess.run([sys.executable,str(source/'scripts/pricovery_filters.py'),str(out/'PricoveryFilters'),'--fixture'],check=True)
subprocess.run(['xcodegen','generate','--spec',str(out/'project.yml')],cwd=out,check=True)
try:
 subprocess.run(['xcrun','simctl','bootstatus',args.device,'-b'],check=True)
 def capture_midgesture():
  log_path=out/'native-ui.log'
  for _ in range(4000):
   if log_path.exists() and 'MID_GESTURE_CAPTURE' in log_path.read_text(errors='replace'):
    import time
    for i in range(3):
     time.sleep(0.65)
     subprocess.run(['xcrun','simctl','io',args.device,'screenshot',str(out/f'midgesture-{i}.png')],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
    return
   import time;time.sleep(0.4)
 threading.Thread(target=capture_midgesture,daemon=True).start()
 with (out/'native-ui.log').open('w') as log:
  code=subprocess.run(['xcodebuild','-project',str(out/'PairUIFixture.xcodeproj'),'-scheme','PairUIFixture','-destination','platform=iOS Simulator,id='+args.device,'-derivedDataPath',str(args.derived_data or out/'DerivedData'),'-resultBundlePath',str(out/'PairUI.xcresult'),'-parallel-testing-enabled','NO','-jobs','2']+['-only-testing:PairUITests/PairUITests/'+name for name in args.only]+['test'],stdout=log,stderr=subprocess.STDOUT).returncode
 print('XCTEST_STATUS',code,'LISTING_REQUESTS',listings)
 if any(n!=1 for n in listings.values()):code=1
 try:
  data=Path(cmd('xcrun','simctl','get_app_container',args.device,'org.pricovery.qa.b16.ui','data').strip())/'Documents'/'transition.json'
  if data.exists():shutil.copy2(data,out/'transition.json')
 except subprocess.CalledProcessError:pass
finally:
 (out/'requests.json').write_text(json.dumps(requests,indent=2));server.shutdown()
 subprocess.run(['xcrun','simctl','uninstall',args.device,'org.pricovery.qa.b16.ui'],check=False)
sys.exit(code)
