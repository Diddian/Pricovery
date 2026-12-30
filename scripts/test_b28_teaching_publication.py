import sys,pathlib,tempfile,subprocess
s=pathlib.Path(sys.argv[1]).read_text()
assert 'publish: (() -> Bool)? = nil' in s, 'B27 saved active lesson before real handoff validation'
assert s.count('commitVerifiedTeaching(entry:')>=3, 'both teaching screens must share publication gate'
start=s.index('fileprivate func commitVerifiedTeaching(');end=s.index('static func matchesPreview',start);gate=s[start:end]
assert gate.index('prepareReviewedInstallation(batch') < gate.index('SitePrivacy.writeLesson') < gate.index('activateLessonSource(proposed)') < gate.index('applyReviewedInstallation(finalPlan')
assert 'persistProfiles(proposed.registry)' in gate and 'rememberLesson(' not in gate
assert 'let undo=self.stageVerifiedFocus(plan,batch:batch,owner:proposed.owner)' in gate and 'undoStage?()' in gate
assert 'let focusID=request.publishedFocusID' in s and 'request.publishedFocusID.map' in s
# Real production journal/writeLesson bodies; only unrelated selector models/hash/keys stubbed.
a=s.index('    private static let lessonJournal =');b=s.index('    private static func lessonKeys(',a);header=s[a:b]
a=s.index('    private static func snapshot(',b);b=s.index('    static func draftDigest(',a);journal=s[a:b]
a=s.index('    static func writeLesson<T>');b=s.index('    // The automatic muted-play option',a);write=s[a:b]
stubs='''import Foundation
private enum SitePrivacy {
 struct LessonRevision:Codable,Equatable {let digest:String}
 struct LessonVerificationReceipt:Codable,Equatable {let draftDigest:String;let valid:Bool}
 struct StoredLessonVerification:Codable {let schema:Int;let revision:LessonRevision;let receipt:LessonVerificationReceipt;let verifiedAt:Date}
 static let stem="pricovery.privacy.v1.fixture-b28-" + UUID().uuidString
 static func scopedPairMethodKey(_ page:URL,profile:UUID)->String? { stem }
 static func lessonKeys(_ page:URL,profile:UUID)->Set<String> { [stem,stem+".verification.v1"] }
 static func rules(_ page:URL,_ profile:UUID)->String { UserDefaults.standard.string(forKey:stem) ?? "old" }
 static func fields(_ page:URL,_ profile:UUID)->String { "fields" }
 static func draftDigest(rules:String,fields:String)->String? {rules+fields}
 static func lessonRevision(_ page:URL,profile:UUID)->LessonRevision? { .init(digest:rules(page,profile)) }
 static func set(_ value:String){ UserDefaults.standard.set(value,forKey:stem) }
'''
tests='''
}
private let page=URL(string:"https://fixture.test/feed")!, profile=UUID(),prefs=UserDefaults.standard
private let priorRegistry=prefs.object(forKey:"pricovery.profiles.v1"),priorLast=prefs.object(forKey:"pricovery.lastProfile")
SitePrivacy.set("old");prefs.set("old-registry",forKey:"pricovery.profiles.v1");prefs.set("old-profile",forKey:"pricovery.lastProfile")
private let old=SitePrivacy.lessonRevision(page,profile:profile)!
private let receipt=SitePrivacy.LessonVerificationReceipt(draftDigest:"newfields",valid:true)
var prepared=false
private let rejected:Bool?=SitePrivacy.writeLesson([page],profile:profile,expected:[page:old],receipt:receipt,publish:{ prepared=true;return false }) {
 SitePrivacy.set("new");prefs.set("new-registry",forKey:"pricovery.profiles.v1");prefs.set("new-profile",forKey:"pricovery.lastProfile");return true
}
assert(prepared && rejected==nil && SitePrivacy.rules(page,profile)=="old")
assert(prefs.string(forKey:"pricovery.profiles.v1")=="old-registry" && prefs.string(forKey:"pricovery.lastProfile")=="old-profile")
assert(prefs.object(forKey:SitePrivacy.stem+".verification.v1")==nil && prefs.object(forKey:"pricovery.lesson.write-journal.v1")==nil)
var checked=false
private let accepted:Bool?=SitePrivacy.writeLesson([page],profile:profile,expected:[page:old],receipt:receipt,publish:{checked=true;return true}){SitePrivacy.set("new");return true}
assert(accepted==true && checked && SitePrivacy.rules(page,profile)=="new")
private let current=SitePrivacy.lessonRevision(page,profile:profile)!
let priorReceipt=prefs.data(forKey:SitePrivacy.stem+".verification.v1")
private let nextReceipt=SitePrivacy.LessonVerificationReceipt(draftDigest:"nextfields",valid:true)
private let refused:Bool?=SitePrivacy.writeLesson([page],profile:profile,expected:[page:current],receipt:nextReceipt,publish:{false}){SitePrivacy.set("next");return true}
assert(refused==nil && SitePrivacy.rules(page,profile)=="new" && prefs.data(forKey:SitePrivacy.stem+".verification.v1")==priorReceipt)
for key in [SitePrivacy.stem,SitePrivacy.stem+".verification.v1"] {prefs.removeObject(forKey:key)}
if let priorRegistry { prefs.set(priorRegistry,forKey:"pricovery.profiles.v1") } else {prefs.removeObject(forKey:"pricovery.profiles.v1")}
if let priorLast { prefs.set(priorLast,forKey:"pricovery.lastProfile") } else {prefs.removeObject(forKey:"pricovery.lastProfile")}
print("6 executable journal rollback/publication assertions + 6 integration contracts passed")
'''
with tempfile.TemporaryDirectory() as d:
 f=pathlib.Path(d)/'lesson.swift';f.write_text(stubs+header+journal+write+tests);subprocess.run(['swift',str(f)],check=True)
