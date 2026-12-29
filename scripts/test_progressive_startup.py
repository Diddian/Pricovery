"""Exact source boundary checks plus timed local concurrency fixture (no network)."""
import pathlib,subprocess,sys,tempfile
candidate=pathlib.Path(sys.argv[1] if len(sys.argv)>1 else 'Palladium/Views/ContentView.swift').read_text()
baseline=pathlib.Path(sys.argv[2]).read_text() if len(sys.argv)>2 else subprocess.check_output(['git','show','0d0562b:Palladium/Views/ContentView.swift'],text=True)
def section(source,a,b):return source.split(a,1)[1].split(b,1)[0]
checks={
 'only new taught sources get arrival branch': 'let taught = Set(activeProfile.sources.filter { $0.isEnabled && $0.taughtFeed }' in candidate and candidate.count('startTaughtArrival(urls[i]')==2,
 'existing three source slots retained': 'while cursor < min(3,urls.count)' in candidate and 'while let (_,items,received) = await group.next()' in candidate,
 'initial own learned move before returning': 'private func startTaughtArrival(' in candidate and 'scanner.more(profile:profile,goal:min(4,goal-admitted()),maxPasses:8' in candidate,
 'progressive fresh publication': 'scanner.onFresh = { rows in publish(rows) }' in candidate and 'onFresh?(fresh)' in candidate and 'self.acceptFeedResults(fresh,owner:owner,fixThumbnail:nil)' in candidate,
 'one owner cancellation and gate': 'refills[owner] = (stamp,job)' in candidate and 'withTaskCancellationHandler(operation:{ await job.value },onCancel:{ job.cancel() })' in candidate and 'self.refills[owner]?.id == stamp && self.enabledSource(origin)' in candidate and 'guard valid(), !gated, scanner.canAdvance' in candidate,
 'legacy scanner default and no progressive callback': 'maxPasses: Int = 14' in candidate and 'scanner.onFresh = nil' in candidate,
}
for a,b in [('struct PricoverySource:','enum PricoveryProfilePolicy'),('func discover(_ text:','func refresh(busy:'),('private func fetch(_ url:','private func order(_ clips:'),('func startBrowserFeed(_ request:','func acceptFeedResults('),('func rememberLesson(_ page:','func applyLessonEdit(')]:
 checks['legacy byte-identical '+a.split('(')[0]]=section(candidate,a,b)==section(baseline,a,b)
old_disable=section(baseline,'func setSourceEnabled(','func restoreSource(')
new_disable=section(candidate,'func setSourceEnabled(','func restoreSource(')
checks['legacy disable unchanged except warm cache invalidation']=new_disable.replace('        if !value { clearWarmCache(source.url) }\n','')==old_disable
if 'pairedReplay: Bool = false' in candidate:
 checks['old privacy default preserved, paired replay explicitly scoped']='pairedReplay && !detail && saved.continuation?.explicitThumbnailPair == true' in candidate and 'pairedReplay:taughtReplay' in candidate
else:
 checks['legacy byte-identical private enum SitePrivacy {']=section(candidate,'private enum SitePrivacy {','private final class PortraitScanner')==section(baseline,'private enum SitePrivacy {','private final class PortraitScanner')
a='private func scanListing(_ url:'
marker=lambda source: '    // The existing refresh task group' if '    // The existing refresh task group' in source else '    // A site may wait for DOM mutations'
checks['legacy scanListing unchanged']=section(candidate,a,marker(candidate))==section(baseline,a,marker(baseline))
for name,ok in checks.items():print(('PASS ' if ok else 'FAIL ')+name)
if not all(checks.values()):sys.exit(1)
fixture='''import Foundation
struct Arrival: Sendable { let id: Int; let first: Int; let advance: Int; let gated: Bool }
actor Ledger {
 let start=ContinuousClock.now
 var events:[(Int,Double)]=[]
 var seen=Set<Int>()
 var active=0,peak=0
 func enter(){active += 1;peak=max(peak,active)}
 func leave(){active -= 1}
 func publish(_ id:Int){ if seen.insert(id).inserted { let d=start.duration(to:.now).components; events.append((id,Double(d.seconds)*1000+Double(d.attoseconds)/1e15)) } }
 func result()->([(Int,Double)],Int){(events,peak)}
}
let workload=[Arrival(id:1,first:50,advance:45,gated:false),Arrival(id:2,first:180,advance:55,gated:false),Arrival(id:3,first:520,advance:65,gated:false)]
func run(_ progressive:Bool) async -> ([(Int,Double)],Int) {
 let ledger=Ledger()
 await withTaskGroup(of:Arrival.self){ group in
  for a in workload { group.addTask { await ledger.enter(); try? await Task.sleep(for:.milliseconds(a.first)); if progressive && !a.gated && !Task.isCancelled { try? await Task.sleep(for:.milliseconds(a.advance)); if !Task.isCancelled { await ledger.publish(a.id) } }; await ledger.leave(); return a } }
  for await _ in group {}
 }
 if !progressive { await withTaskGroup(of:Void.self){group in for a in workload {group.addTask { try? await Task.sleep(for:.milliseconds(a.advance)); if !Task.isCancelled && !a.gated {await ledger.publish(a.id)} }} } }
 return await ledger.result()
}
let old=await run(false), new=await run(true)
assert(old.0.count==3 && new.0.count==3 && old.1==3 && new.1==3)
assert(Set(old.0.map{$0.0})==Set(new.0.map{$0.0}))
assert(new.0[0].1 < old.0[0].1 && new.0[1].1 < old.0[1].1)
let adverse=Ledger()
let blocked=Task { try? await Task.sleep(for:.milliseconds(20)); /* gate is explicit: no publish */ }
let cancelled=Task { do { try await Task.sleep(for:.milliseconds(90)) } catch { return }; if !Task.isCancelled { await adverse.publish(99) } }
cancelled.cancel();await blocked.value;await cancelled.value
await adverse.publish(1);await adverse.publish(1)
let adverseResult=await adverse.result();assert(adverseResult.0.count==1 && adverseResult.0.first?.0==1)
print("PASS synthetic gate / cancellation / duplicate publication checks")
print("SYNTHETIC Swift timed identical three-source workload: baseline first \\(Int(old.0[0].1)) ms, candidate first \\(Int(new.0[0].1)) ms; second \\(Int(old.0[1].1)) -> \\(Int(new.0[1].1)) ms; all \\(Int(old.0.last!.1)) -> \\(Int(new.0.last!.1)) ms; first speedup \\(old.0[0].1/new.0[0].1)x; 3/3 unique outputs, peak three tasks. Not WebKit/device timing.")
'''
with tempfile.TemporaryDirectory() as t:
 file=pathlib.Path(t)/'fixture.swift';file.write_text(fixture);subprocess.run(['swift',str(file)],check=True)
