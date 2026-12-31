#!/usr/bin/env python3
"""Synthetic B18 list/source policy, exact source guards, and extracted per-item atomic history logic."""
from pathlib import Path
import subprocess, tempfile,sys
root=Path(__file__).resolve().parents[1]
p=Path(sys.argv[1]) if len(sys.argv)>1 else root/'Palladium/Views/ContentView.swift'
s=p.read_text()
def extract(start):
 a=s.index(start);i=s.index('{',a)+1;depth=1
 while depth:
  if s[i]=='{':depth+=1
  elif s[i]=='}':depth-=1
  i+=1
 return s[a:i]
checks={
 'preferred + learned exact owner guarded persisted tag removals': 'func removeInterest(_ tag: String, learned: Bool = false, owner: UUID? = nil)' in s and 'model.removeInterest(tag,learned:true,owner:owner)' in s and 'model.removeInterest(tag,owner:owner)' in s and 'guard persistProfiles(updated)' in s,
 'profile row trailing reveal then explicit confirmation, no full swipe': 'Button("Delete profile",systemImage:"trash",role:.destructive) { requestDelete(profile) }' in s and '.alert("Delete profile?"' in s and 'Button("Delete profile",role:.destructive) { model.deleteProfile(profile.id) }' in s,
 'profile registry durable receipt before persisted removal and safe transition': 'guard savePendingProfileDeletions(oldPending + [id])' in s and 'guard persistProfiles(plan.profiles)' in s and 'if profileID != plan.active { transitionProfile(plan.active); chosen = true }' in s,
 'interrupted receipt excludes any still-live profile, explicit retry': 'guard !profiles.contains(where:{ $0.id == id }) else { continue }' in s and 'Retry private profile data removal' in s and 'pendingProfileDeletions = (prefs.stringArray(forKey:Self.pendingDeletionKey)' in s,
 'private owner exact deletion and shared lessons untouched': 'ledger.eraseRemovedProfile(id)' in s and 'for url in [file(id),archive(id)]' in s and 'PricoveryListPolicy.profileKey(key,owner:id)' in s and 'await PricoveryPosterDisk.shared.eraseProfile(id)' in s and 'try await WKWebsiteDataStore.remove(forIdentifier:id)' in s,
 'late poster writes blocked for erased UUID and failed cleanup held': '!erasedOwners.contains(owner)' in s and 'if collectionsErased && postersErased && prefsErased && sessionErased' in s,
 'history row per-entry swipe/accessibility and atomic ownership': 'Button("Remove",systemImage:"trash",role:.destructive) { store.removeHistory(entry) }' in s and '.accessibilityAction(named:Text("Remove from history"))' in s and 'guard owner == entry.owner, collections.history.contains(entry)' in s,
 'history shared poster protected': 'let shared = items + collections.likes + collections.playlists.flatMap(\\.entries)' in s and 'PricoveryPosterDisk.shared.remove(entry.owner,id:entry.id,child:entry.child)' in s,
 'playlist remove exact existing action and reset selected list': 'if store.deleteList(list.id,owner:owner), listID == list.id { listID = nil }' in s and 'Button("Remove",systemImage:"trash",role:.destructive) { store.place(entry,in:id,remove:true) }' in s,
 'two-column grid unchanged, no ambiguous destructive row swipe': 'let j = i * 2' in s and 'savedTile(items[j+1])' in s,
 'source URL opens native save/cancel editor with explicit consequence': '.sheet(item:$editingSource) { item in sourceEditSheet(item) }' in s and 'Button("Cancel") { editingSource = nil }' in s and 'The source keeps its priority and enabled state.' in s,
 'source edit guard exact profile, old snapshot, duplicate, fixed priority': 'owner == profileID, let i = profiles.firstIndex(where:{ $0.id == owner })' in s and 'profiles[i].sources.firstIndex(of:original)' in s and '!profiles[i].sources.contains(where:{ $0.url == url.absoluteString })' in s and 'updated[i].sources[index] = replacement' in s,
 'source identity clears both warm caches before durable edit and cancels generation': 'clearWarmCache(original.url)\n        clearWarmCache(replacement.url)\n        guard persistProfiles(updated) else { return false }' in s and 'SitePrivacy.clearScopedPair(page,owner)' in s and 'resetFeed()' in extract('func editSource(') if 'func editSource(' in s else False,
 'source reorder is durably published without a feed reset, delete/undo preserved': 'model.moveSources(from,to:to)' in s and 'guard persistProfiles(updated)' in extract('func moveSources(') and 'resetFeed' not in extract('func moveSources(') and 'return model.removeSource(source) ? RemovedSource(' in s and 'Button("Undo removal")' in s,
 'no cross-profile source edit and cancellation on profile change': '.onChange(of:model.profileID) { _,_ in editingSource = nil; removed = [] }' in s and 'duplicate || item.owner != model.profileID' in s,
}
for k,v in checks.items():print(('PASS' if v else 'FAIL'),k)
print('source',sum(checks.values()),'/',len(checks))
if 'private enum PricoveryListPolicy' not in s:raise SystemExit(1)
policy='\n'.join(extract(v) for v in ('struct PricoverySource:', 'struct PricoveryProfile:', 'private enum PricoveryListPolicy'))
fixture='import Foundation\n'+policy+r'''
func test(_ value:Bool,_ name:String){ precondition(value,name); print("PASS",name) }
let a=PricoveryProfile(id:UUID(),name:"A",sources:[]), b=PricoveryProfile(id:UUID(),name:"B",sources:[]), c=PricoveryProfile(id:UUID(),name:"C",sources:[])
let all=[a,b,c]
private let inactive=PricoveryListPolicy.removeProfile(c.id,profiles:all,active:a.id,defaultProfile:b.id)
test(inactive?.profiles.map(\.id)==[a.id,b.id] && inactive?.active==a.id && inactive?.defaultProfile==b.id,"inactive profile keeps active/default and order")
private let active=PricoveryListPolicy.removeProfile(a.id,profiles:all,active:a.id,defaultProfile:c.id)
test(active?.active==c.id && active?.defaultProfile==c.id,"active deletion selects remaining default")
private let both=PricoveryListPolicy.removeProfile(a.id,profiles:all,active:a.id,defaultProfile:a.id)
test(both?.active==b.id && both?.defaultProfile==nil,"active+default deletion chooses first remaining and clears default")
private let def=PricoveryListPolicy.removeProfile(b.id,profiles:all,active:a.id,defaultProfile:b.id)
test(def?.active==a.id && def?.defaultProfile==nil,"inactive default deletion clears default only")
test(PricoveryListPolicy.removeProfile(a.id,profiles:[a],active:a.id,defaultProfile:nil)==nil,"last profile protected")
test(PricoveryListPolicy.removeProfile(UUID(),profiles:all,active:a.id,defaultProfile:nil)==nil,"stale delete rejected")
test(PricoveryListPolicy.removeProfile(a.id,profiles:all,active:UUID(),defaultProfile:nil)==nil,"invalid active identity rejected")
let id=a.id.uuidString
for key in ["pricovery.choices.\(id).less","pricovery.route.\(id).example.test.play.dom","pricovery.privacy.v1.\(id).example.test.inspectPrompts","pricovery.tryPlay.\(id).method","pricovery.pair.method.v1.\(id).digest","pricovery.warm.v1.\(id)","pricovery.excluded.v1.\(id)"] { test(PricoveryListPolicy.profileKey(key,owner:a.id),"exact private key \(key.split(separator:".")[1])") }
for key in ["pricovery.method.v2.example.test.hash","pricovery.pair.method.v1.\(b.id.uuidString).digest","pricovery.choices.\(b.id.uuidString).less","pricovery.warm.v1.\(id)-extra","pricovery.profiles.v1","pricovery.muted"] { test(!PricoveryListPolicy.profileKey(key,owner:a.id),"shared/other/lookalike key retained") }
let src=PricoverySource(url:"https://example.test/old",useSession:true,enabled:false,taughtPage:"https://example.test/learned",demonstrationKeys:["hash"])
func replacement(_ raw:String)->PricoverySource? { PricoveryListPolicy.replacement(src,url:URL(string:raw)!) }
let same=replacement("https://example.test/new?tag=one")
test(same?.url=="https://example.test/new?tag=one" && same?.useSession==true && same?.isEnabled==false,"same secure origin keeps session/disabled and exact URL")
test(same?.taughtPage==nil && same?.demonstrationKeys==nil,"changed identity drops source-specific lesson/demo hashes")
test(replacement("https://other.test/new")?.useSession==false,"cross domain no session transfer")
test(replacement("https://sub.example.test/new")?.useSession==false,"different subdomain no session transfer")
test(replacement("http://example.test/new")?.useSession==false,"scheme downgrade no permission transfer")
test(replacement("https://example.test:444/new")?.useSession==false,"port different origin no permission transfer")
test(replacement("https://example.test:443/new")?.useSession==true,"explicit default HTTPS port same origin")
test(replacement(src.url)==nil,"unchanged identity no reset")
test(replacement("https://user:pass@example.test/new")==nil,"credential URL rejected")
test(replacement("file:///tmp/other")==nil,"non-web source rejected")
'''
with tempfile.TemporaryDirectory() as d:
 f=Path(d)/'policy.swift';f.write_text(fixture);exe=Path(d)/'policy';subprocess.run(['swiftc',str(f),'-o',str(exe)],check=True);subprocess.run([str(exe)],check=True)
# Actual removeHistory body with a disposable JSON fixture; startup reload confirms only that one exact owner's row is gone.
method=extract('@discardableResult func removeHistory(')
if not all(checks.values()):raise SystemExit(1)
fixture=r'''
import Foundation
actor PricoveryPosterDisk {
 static let shared=PricoveryPosterDisk()
 var removed:[String]=[]
 func remove(_ owner:UUID,id:String,child:Int?)->Bool { removed.append(id);return true }
}
@MainActor final class Ledger {
 struct Entry:Codable,Equatable { let id:String;let owner:UUID;let saved:Date;let child:Int? }
 struct Playlist:Codable { var entries:[Entry] }
 struct Collections:Codable { var history:[Entry];var likes:[Entry]=[];var playlists:[Playlist]=[] }
 var owner:UUID?;var items:[Entry]=[];var collections:Collections;var error:String?;let file:URL;var fail=false
 init(owner:UUID,entries:[Entry],file:URL){self.owner=owner;self.collections=Collections(history:entries);self.file=file}
 func edit(_ body:(inout Collections)->Void)->Bool { guard !fail else{return false};var copy=collections;body(&copy);do {let bytes=try JSONEncoder().encode(copy);try bytes.write(to:file,options:.atomic); guard try Data(contentsOf:file)==bytes else{return false};collections=copy;return true} catch{return false} }
 METHOD
}
@main struct Runner {
 @MainActor static func main() async throws {
 let a=UUID(),b=UUID(),d=Date();let first=Ledger.Entry(id:"one",owner:a,saved:d,child:nil), second=Ledger.Entry(id:"two",owner:a,saved:d,child:1), other=Ledger.Entry(id:"one",owner:b,saved:d,child:nil)
 let url=URL.temporaryDirectory.appendingPathComponent(UUID().uuidString);defer{try? FileManager.default.removeItem(at:url)}
 let ledger=Ledger(owner:a,entries:[first,second],file:url);ledger.items=[first]
 precondition(!ledger.removeHistory(other) && ledger.collections.history.count==2,"cross-owner rejected")
 let stale=Ledger.Entry(id:"one",owner:a,saved:d.addingTimeInterval(-2),child:nil);precondition(!ledger.removeHistory(stale),"stale history row rejected")
 ledger.fail=true;precondition(!ledger.removeHistory(second) && ledger.collections.history.count==2,"failure leaves UI and records intact");ledger.fail=false
 precondition(ledger.removeHistory(first),"confirmed item")
 let disk=try JSONDecoder().decode(Ledger.Collections.self,from:Data(contentsOf:url));precondition(disk.history==[second] && ledger.items==[first],"one persistent history removal only, shared bookmark preserved")
 try? await Task.sleep(nanoseconds:100_000_000);let before=await PricoveryPosterDisk.shared.removed;precondition(before.isEmpty,"shared cache not removed")
 precondition(ledger.removeHistory(second),"second exact history item");try? await Task.sleep(nanoseconds:100_000_000);let after=await PricoveryPosterDisk.shared.removed;precondition(after==["two"],"unshared cache targeted")
 print("PASS actual removeHistory: cross owner, stale item, failed persistence, one exact durable row, shared reference, unshared cache")
 }
}
'''.replace('METHOD',method)
with tempfile.TemporaryDirectory() as d:
 f=Path(d)/'history.swift';f.write_text(fixture);exe=Path(d)/'history';subprocess.run(['swiftc','-parse-as-library',str(f),'-o',str(exe)],check=True);subprocess.run([str(exe)],check=True)
