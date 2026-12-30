from pathlib import Path
import os,subprocess,tempfile
root=Path(__file__).resolve().parents[1]
v=(root/'Palladium/Views/ContentView.swift').read_text()
feedback=v.split('private func interest(',1)[1].split('private func contextHeader(',1)[0]
checks=[('local labels and actions','"Interested"' in v and 'feedbackAction(clip,positive:false' in v),('local rank and hide','model.feedback(clip,delta:positive ? 3 : -3,toggle:positive && toggle)' in feedback and 'if !positive { model.block(clip,domain:false) }' in v),('website teaching is explicit and local action never blocks','Menu("Website feedback"' not in v and 'Identify Interested control' in v and 'Identify Not interested control' in v and 'lesson.hasVerifiedControl' in feedback and 'forceTeaching:true' in v and 'showFeedbackLesson' not in feedback.split('private func feedbackLesson')[0] and 'feedbackAction' in v),('no such button fallback','No such button' in v and 'Website control marked unavailable for this source' in v),('source ownership and save','visit.profile == profileID' in v and '$0.url == visit.source && $0.isEnabled' in v and 'guard persistProfiles(updated)' in v),('local undo does not revisit website','let adding = positive && !isLiked(clip)' in feedback and 'adding ? feedbackLesson' in feedback),('exact original post and stale protection','currentPage == page' in v and 'generation == token' in v and 'The control moved or changed' in v),('existing profile/source lesson ownership','var interestControls: [String:String]? = nil' in v and 'source.interestControls?' in v),('website result unverified','Website action unverified.' in v),('prior source edit clears lesson','return PricoverySource(url:url.absoluteString,useSession:sameOrigin && old.useSession,enabled:old.enabled)' in v)]
if 'private struct PricoveryInterestBrowser' in v:
 section=v.split('private struct PricoveryInterestBrowser',1)[1].split('private struct PricoveryFeedView',1)[0]
 checks.append(('no programmatic website actions', not any(x in section for x in ['.click(', 'dispatchEvent(', 'SitePrivacy.apply(', 'SitePrivacy.install(', 'innerText','textContent'])))
else: checks.append(('no programmatic website actions',False))
for name,passed in checks: print('PASS' if passed else 'FAIL',name)
print(f'{sum(p for _,p in checks)}/{len(checks)} source')
if not all(p for _,p in checks): raise SystemExit(1)
start=v.index('private struct PricoveryInterestVisit:');end=v.index('private enum PricoveryWebsiteControl',start)-len('@MainActor\n')
sourceStart=v.index('struct PricoverySource:');sourceEnd=v.index('struct PricoveryProfile:',sourceStart)
code='import Foundation\n'+v[sourceStart:sourceEnd]+v[start:end]+'''
func check(_ name:String,_ value:Bool){precondition(value,name);print("PASS",name)}
let source="https://example.test/feed"
let old=try! JSONDecoder().decode(PricoverySource.self,from:Data(#"{"url":"https://example.test/feed","useSession":true}"#.utf8))
check("legacy source optional lesson decodes",old.interestControls == nil && old.useSession)
var taught=old;taught.interestControls=["Interested":"button:nth-of-type(1)"]
let renewed=try! JSONDecoder().decode(PricoverySource.self,from:JSONEncoder().encode(taught))
check("structural lesson survives source encode/reopen",renewed == taught && renewed.interestControls?["Interested"] == "button:nth-of-type(1)")
check("same origin exact post",PricoveryInterestVisit.post("https://example.test/post/42",source:source) != nil)
check("no URL",PricoveryInterestVisit.post(nil,source:source) == nil)
check("different host",PricoveryInterestVisit.post("https://cdn.example.test/post/42",source:source) == nil)
check("different port",PricoveryInterestVisit.post("https://example.test:444/post/42",source:source) == nil)
check("http",PricoveryInterestVisit.post("http://example.test/post/42",source:source) == nil)
check("root page",PricoveryInterestVisit.post("https://example.test/",source:source) == nil)
check("same source not post",PricoveryInterestVisit.post(source,source:source) == nil)
check("direct media does not open a website lesson",PricoveryInterestVisit.post("https://example.test/clip.mp4",source:source) == nil)
check("fragment cannot masquerade as post",PricoveryInterestVisit.post(source+"#other",source:source) == nil)
check("credentials blocked",PricoveryInterestVisit.post("https://user:pass@example.test/post/42",source:source) == nil)
check("valid structural selector",PricoveryInterestVisit.safeSelector("body:nth-of-type(1) > div:nth-of-type(3) > button:nth-of-type(2)"))
check("scanned selector becomes exact canonical control path",PricoveryInterestVisit.controlPath("body>div:nth-of-type(3)>button:nth-of-type(2)") == "body:nth-of-type(1) > div:nth-of-type(3) > button:nth-of-type(2)")
check("scanned selector injection blocked",PricoveryInterestVisit.controlPath("body>button:nth-of-type(1),div") == nil)

check("no IDs",!PricoveryInterestVisit.safeSelector("#private-account"))
check("no attributes",!PricoveryInterestVisit.safeSelector("button[aria-label='Like']"))
check("no selector list",!PricoveryInterestVisit.safeSelector("button:nth-of-type(1),div:nth-of-type(2)"))
check("no invalid index",!PricoveryInterestVisit.safeSelector("button:nth-of-type(0)"))
'''
with tempfile.TemporaryDirectory() as d:
 f=Path(d)/'check.swift'; f.write_text(code);subprocess.run(['swift',str(f)],check=True)
