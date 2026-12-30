"""Actual Foundation SitePrivacy storage methods; only unrelated platform helpers stubbed."""
from pathlib import Path
import tempfile,subprocess,sys
s=Path(sys.argv[1] if len(sys.argv)>1 else 'Palladium/Views/ContentView.swift').read_text()
a=s.index('private enum FeedDirection:');b=s.index('private struct FeedPosition:',a)
plan=s[a:b]
a=s.index('    struct Rules: Codable, Equatable {');b=s.index('    struct Lesson: Identifiable',a)
storage=s[a:b]
a=s.index('    enum Role: String, CaseIterable');b=s.index('    static let textLabelCandidates',a)
storage=s[a:b]+'\n'+storage
a=s.index('    static func labelScope(');b=s.index('    static func applyFields(',a)
storage=s[a:b]+'\n'+storage
a=s.index('    static func listingURL(_ page: URL) -> URL?');b=s.index('    // Keep an entry point',a)
normalize=s[a:b]
h=r'''
import Foundation
#if canImport(CryptoKit)
import CryptoKit
#endif
enum PricoveryBookmarks {
    static func fingerprint(_ s:String)->String {
        #if canImport(CryptoKit)
        return Data(SHA256.hash(data:Data(s.utf8))).base64EncodedString()
        #else
        // Portable fixture only: exact SHA256 via system digest executable.
        let proc=Process(),input=Pipe(),output=Pipe()
        proc.executableURL=URL(fileURLWithPath:"/usr/bin/sha256sum")
        proc.standardInput=input;proc.standardOutput=output
        try! proc.run()
        input.fileHandleForWriting.write(Data(s.utf8));try! input.fileHandleForWriting.close()
        let raw=String(data:output.fileHandleForReading.readDataToEndOfFile(),encoding:.utf8)!
        proc.waitUntilExit()
        let hex=String(raw.prefix(64))
        return Data(stride(from:0,to:64,by:2).map { i in
            let a=hex.index(hex.startIndex,offsetBy:i),b=hex.index(a,offsetBy:2)
            return UInt8(hex[a..<b],radix:16)!
        }).base64EncodedString()
        #endif
    }
}
private struct PricoveryClip { let url:String; var postLink:String?=nil; var accountSource:String?=nil; var thumbnail:String?=nil; var isImage=false; var gallery:[PricoveryClip]?=nil; var cardEvidence:FeedCardEvidence?=nil; var title:String=""; var caption:String?=nil; var labelledTitle:Bool?=nil; var labelledCaption:Bool?=nil }
private struct SnapshotPair { let poster:PricoveryClip; let video:PricoveryClip }
enum PricoveryProfilePolicy {
    static func playlist(_ u:URL)->Bool { false }
    static func youtubeID(_ s:String)->String? { nil }
    static func isYouTube(_ u:URL)->Bool { false }
NORMALIZE
}
private enum SitePrivacy {
STORAGE
}
'''
tests=r'''
let p=UUID(), q=UUID()
let host="pair-fixture-"+UUID().uuidString.lowercased()+".test"
let one=URL(string:"https://"+host+"/feed?category=one")!
let two=URL(string:"https://"+host+"/feed?category=two")!
let tagged=URL(string:one.absoluteString+"&utm_source=ignored")!
do {
let videoShape = "article|img>a|attribute"
func cover(_ i:Int, shape:String = videoShape) -> PricoveryClip {
    let path = "https://objects.test/media/asset-\(i * 13).mp4?token=synthetic"
    return .init(url:"https://images.test/\(i * 29).jpg",postLink:"https://fixture.test/post/\(i)",accountSource:"https://fixture.test/feed",
        isImage:true,cardEvidence:.init(shape:shape,role:.thumbnail,stream:path))
}
var correction = FeedContinuation()
precondition(!correction.recordCard(cover(1),action:.pair))
precondition(correction.observedPair(cover(2)) == nil)
precondition(!correction.recordCard(cover(1),action:.pair))
precondition(correction.recordCard(cover(2),action:.pair))
let sample = (1...12).map { cover($0) }
let decodedRules = try JSONDecoder().decode(FeedContinuation.self,from:JSONEncoder().encode(correction))
let current = sample.compactMap(decodedRules.observedPair)
precondition(Set(current).count == 12)
precondition(zip(sample,current).allSatisfy { $0.cardEvidence?.stream == $1.absoluteString })
precondition(decodedRules.observedPair(cover(44))?.absoluteString == cover(44).cardEvidence?.stream)
precondition(decodedRules.observedPair(cover(45,shape:"post|img|attribute")) == nil)
let relocated = cover(46,shape:"article|img>div>a>section|attribute")
precondition(decodedRules.observedPair(relocated)?.absoluteString == relocated.cardEvidence?.stream)
let photo = PricoveryClip(url:"https://images.test/photo.jpg",isImage:true,
                          cardEvidence:.init(shape:"article|img|photo",role:.photo,stream:nil))
let ad = PricoveryClip(url:"https://images.test/promo.jpg",isImage:true,
                       cardEvidence:.init(shape:"article|img>a|ad",role:.ad,stream:nil))
precondition(decodedRules.observedPair(photo) == nil)
precondition(correction.recordAd(ad) && correction.excludedAd(ad) && !correction.excludedAd(photo))
precondition(correction.recordPhoto(photo,resource:photo.url) && !correction.suppressedPoster(photo))
precondition(correction.hidePhoto(cover(2)) && correction.suppressedPoster(cover(2)) && !correction.suppressedPoster(cover(7)))
precondition(correction.hidePhoto(cover(3)) && correction.suppressedPoster(cover(7)) && !correction.suppressedPoster(photo))
let correctionSettings = SitePrivacy.Rules(continuation:decodedRules)
precondition(SitePrivacy.save(correctionSettings,one,p))
precondition(SitePrivacy.rules(one,p).continuation?.observedPair(cover(44)) != nil)
precondition(SitePrivacy.rules(two,p).continuation?.observedPair(cover(44)) == nil)
precondition(SitePrivacy.rules(one,q).continuation?.observedPair(cover(44)) == nil)
SitePrivacy.clearScopedPair(one,p)
print("PASS 12 independent streams, a later card, photo and ad controls, listing and profile boundaries")

}

func cleanup(){
    for k in UserDefaults.standard.dictionaryRepresentation().keys where k.contains(host) ||
        k.hasPrefix("pricovery.pair.method.v1."+p.uuidString+".") || k.hasPrefix("pricovery.pair.method.v1."+q.uuidString+".") {
        UserDefaults.standard.removeObject(forKey:k)
    }
}
var failures=0
func check(_ value:Bool,_ label:String){ if !value { failures += 1 }; print(value ? "PASS" : "FAIL",label) }
private var original=SitePrivacy.Rules();original.continuation=FeedContinuation(direction:.down,route:"watch",idKey:"v")
let oldKey="pricovery.method.v2."+host+"."+PricoveryBookmarks.fingerprint("feed")
UserDefaults.standard.set(try! JSONEncoder().encode(original),forKey:oldKey)
check(SitePrivacy.rules(two,q).continuation?.direction == .down,"legacy shared method unchanged")
private var ordinary=original
ordinary.continuation?.direction = .left
check(SitePrivacy.save(ordinary,one,p),"ordinary lesson saved")
check(SitePrivacy.rules(one,p).continuation?.direction == .left,"ordinary exact source restores")
check(SitePrivacy.rules(two,p).continuation?.direction == .down,"ordinary lesson isolated from same-host listing")
check(SitePrivacy.rules(one,q).continuation?.direction == .down,"ordinary lesson isolated from another profile")
check(SitePrivacy.setTryPlay(true,page:one,profile:p),"explicit session owner can authorize muted play")
check(!SitePrivacy.shouldTryPlay(two,p) && !SitePrivacy.shouldTryPlay(one,q),"other listing/profile cannot inherit new autoplay consent")
let rejected: Int? = SitePrivacy.writeLesson([one,two],profile:p) {
    _ = SitePrivacy.save(ordinary,two,p)
    _ = SitePrivacy.setTryPlay(false,page:one,profile:p)
    return nil
}
check(rejected == nil && SitePrivacy.rules(two,p).continuation?.direction == .down &&
      SitePrivacy.shouldTryPlay(one,p),"failed registry receipt rolls back exact method and permission")
private var manual=original
manual.continuation?.manualPairEvidence=[.init(posterRoute:"watch",posterIDKey:"v",videoRoute:"watch",videoIDKey:"v",sharedIdentity:false)]
check(SitePrivacy.save(manual,one,p),"manual exact source lesson saved")
check(SitePrivacy.rules(one,p).continuation?.manualPairEvidence?.count==1,"same source/profile restores explicit evidence")
check(SitePrivacy.rules(tagged,p).continuation?.manualPairEvidence?.count==1,"tracking parameters normalized")
check(SitePrivacy.rules(two,p).continuation?.manualPairEvidence==nil,"other listing same layout cannot read manual evidence")
check(SitePrivacy.rules(one,q).continuation?.manualPairEvidence==nil,"other profile cannot read manual evidence")
check(SitePrivacy.rules(two,q).continuation?.direction == .down,"unrelated old shared layout preserved")
private var matched=manual
matched.continuation?.thumbnailGroup=PricoveryBookmarks.fingerprint("watch|v")
matched.continuation?.explicitThumbnailPair=true
matched.continuation?.manualPairEvidence=[.init(posterRoute:"watch",posterIDKey:"v",videoRoute:"watch",videoIDKey:"v",sharedIdentity:true)]
check(SitePrivacy.save(matched,one,p),"matched auto structural method exact source saved")
check(SitePrivacy.rules(one,p).continuation?.explicitThumbnailPair==true,"same exact source auto relationship")
check(SitePrivacy.rules(two,p).continuation?.explicitThumbnailPair != true,"other same-profile listing does not inherit auto")
check(SitePrivacy.rules(one,q).continuation?.explicitThumbnailPair != true,"other profile does not inherit auto")
// Exact photo/video association survives a detached storage reload, with only digests.
private let poster=PricoveryClip(url:"https://cdn.fixture.test/thumb.jpg?token=old",postLink:"https://"+host+"/posts/one",isImage:true)
private let video=PricoveryClip(url:"https://cdn.fixture.test/full.mp4?token=old",postLink:"https://"+host+"/videos/two")
private var exact=manual
private let binding=ExactMediaPair.make(.init(poster:poster,video:video))!
exact.continuation?.exactMediaPairs=[binding]
check(SitePrivacy.save(exact,one,p),"exact unlike-post pair saved")
private let detached=SitePrivacy.rules(one,p).continuation!
private let freshPoster=PricoveryClip(url:"https://cdn.fixture.test/thumb.jpg?token=new",postLink:poster.postLink,isImage:true)
private let freshVideo=PricoveryClip(url:"https://cdn.fixture.test/full.mp4?token=new",postLink:video.postLink)
check(detached.suppressedPoster(freshPoster),"refresh exact paired thumbnail suppressed despite rotated token")
check(detached.exactMediaPairs?.first?.matchesVideo(freshVideo)==true,"fresh actual video identity matched across token rotation")
private let otherPost=PricoveryClip(url:freshPoster.url,postLink:"https://"+host+"/posts/other",isImage:true)
check(!detached.suppressedPoster(otherPost),"shared thumbnail on unrelated post not suppressed")
private var hidden = detached
check(hidden.hidePhoto(otherPost),"explicit standalone thumbnail hide")
check(hidden.suppressedPoster(otherPost) && !hidden.suppressedPoster(freshVideo),"hiding a cover preserves its video")
check(hidden.recordPhoto(otherPost,resource:otherPost.url) && !hidden.suppressedPoster(otherPost),"photo correction reverses an explicit hide")
check(SitePrivacy.rules(two,p).continuation?.exactMediaPairs==nil && SitePrivacy.rules(one,q).continuation?.exactMediaPairs==nil,"exact pair isolated source/profile")
private var photo=exact
check(photo.continuation?.recordPhoto(poster,resource:poster.url)==true,"intentional real photo recorded")
check(SitePrivacy.save(photo,one,p),"intentional photo durable")
check(SitePrivacy.rules(one,p).continuation?.explicitPhoto(freshPoster)==true && SitePrivacy.rules(one,p).continuation?.suppressedPoster(freshPoster)==false,"photo overrides prior exact pair after reload")
private let serialized=String(data:try! JSONEncoder().encode(photo.continuation!),encoding:.utf8)!
check(!serialized.contains("https://") && !serialized.contains("token=") && !serialized.contains("cdn.fixture.test"),"no raw signed URL persisted in exact media evidence")

// Exact production storage CAS: failed write must restore fields as well as media.
let oldFields=["body>h1":"title"], newFields=["body>h2":"title"]
check(SitePrivacy.storeFields(oldFields,page:one,profile:p),"prior labels saved")
private let previous=SitePrivacy.rules(one,p)
private let revision=SitePrivacy.lessonRevision(one,profile:p)!
private let otherRevision=SitePrivacy.lessonRevision(two,profile:p)!
private var replacement=previous
replacement.continuation?.direction = .right
let failedWrite:Bool?=SitePrivacy.writeLesson([one],profile:p,expected:[one:revision]){
    _=SitePrivacy.save(replacement,one,p)
    _=SitePrivacy.storeFields(newFields,page:one,profile:p)
    return nil
}
check(failedWrite==nil && SitePrivacy.rules(one,p)==previous && SitePrivacy.fields(one,p)==oldFields,
      "failed transaction restores active media and labels")
check(SitePrivacy.lessonRevision(one,profile:p)==revision,"failed transaction exact revision")
private let draft=SitePrivacy.draftDigest(rules:replacement,fields:newFields)!
private let proof=SitePrivacy.LessonVerificationReceipt(draftDigest:draft,playablePosts:5,automaticLoads:3,negativeControlsPassed:true)
private let inadequate=SitePrivacy.LessonVerificationReceipt(draftDigest:draft,playablePosts:4,automaticLoads:3,negativeControlsPassed:true)
var called=false
let unverified:Bool?=SitePrivacy.writeLesson([one],profile:p,expected:[one:revision],receipt:inadequate){ called=true; return true }
check(unverified==nil && !called,"four posts cannot publish a verified method")
let promoted:Bool?=SitePrivacy.writeLesson([one],profile:p,expected:[one:revision],receipt:proof){
    guard SitePrivacy.save(replacement,one,p),SitePrivacy.storeFields(newFields,page:one,profile:p) else { return nil }
    return true
}
check(promoted==true && SitePrivacy.lessonVerification(one,profile:p)==proof,"tested revision receipt follows committed rule")
check(SitePrivacy.lessonRevision(two,profile:p)==otherRevision,"successful promotion preserves unrelated listing revision")
called=false
let stale:Bool?=SitePrivacy.writeLesson([one],profile:p,expected:[one:revision]){ called=true; return true }
check(stale==nil && !called,"stale revision refuses before touching storage")
private let committed=SitePrivacy.lessonRevision(one,profile:p)!
let different:Bool?=SitePrivacy.writeLesson([one],profile:p,expected:[one:committed],receipt:proof){
    _=SitePrivacy.save(previous,one,p);return true
}
check(different==nil && SitePrivacy.rules(one,p)==replacement && SitePrivacy.lessonVerification(one,profile:p)==proof,
      "post-proof mutation restores prior verified revision")
let snapshot=SitePrivacy.lessonSnapshot(one,profile:p)
let storageKeys=Array(snapshot.keys)
let journalKey="pricovery.lesson.write-journal.v1"
UserDefaults.standard.set(["keys":storageKeys,"previous":snapshot],forKey:journalKey)
for storageKey in storageKeys { UserDefaults.standard.removeObject(forKey:storageKey) }
check(SitePrivacy.recoverInterruptedLessonWrite() && SitePrivacy.rules(one,p)==replacement &&
      SitePrivacy.fields(one,p)==newFields && SitePrivacy.lessonVerification(one,profile:p)==proof,
      "interrupted transaction restores rules, labels and proof together")
check(UserDefaults.standard.object(forKey:journalKey)==nil,"journal clears only after restoration")
check(SitePrivacy.storeFields(oldFields,page:one,profile:p) && SitePrivacy.lessonVerification(one,profile:p)==nil,
      "manual label edit invalidates obsolete proof")


// A staged map leaves an existing verified receipt and active fields untouched.
private let activeBefore=SitePrivacy.lessonRevision(one,profile:p)!
private let baseFields=SitePrivacy.fields(one,p)
private let candidateFields=["body>h3":"title","body>p":"caption"]
check(SitePrivacy.stageFields(candidateFields,page:one,profile:p,expected:activeBefore,previous:baseFields),"stage current draft")
check(SitePrivacy.fields(one,p)==baseFields && SitePrivacy.lessonRevision(one,profile:p)==activeBefore,"stage does not change active rule or revision")
check(SitePrivacy.candidateFields(one,p)==candidateFields && SitePrivacy.candidateFields(two,p) != candidateFields && SitePrivacy.candidateFields(one,q) != candidateFields,"draft source/profile isolation")
check(SitePrivacy.appliedFields(one,lesson:one,profile:p)==baseFields && SitePrivacy.appliedFields(one,lesson:one,profile:p,draft:.init(entry:one,map:candidateFields))==candidateFields,"production sees active, explicit proof sees draft")
check(SitePrivacy.appliedFields(two,lesson:two,profile:p,draft:.init(entry:one,map:candidateFields)) != candidateFields,"proof never migrates to another listing")
check(!SitePrivacy.stageFields(["body>h4":"title"],page:one,profile:p,expected:activeBefore,previous:baseFields),"stale draft CAS rejected")
private let candidateProof=SitePrivacy.LessonVerificationReceipt(draftDigest:SitePrivacy.draftDigest(rules:SitePrivacy.rules(one,p),fields:candidateFields)!,playablePosts:5,automaticLoads:3,negativeControlsPassed:true)
let rolledBack:Bool?=SitePrivacy.writeLesson([one],profile:p,expected:[one:activeBefore],receipt:candidateProof,publish:{false}){
 guard SitePrivacy.promoteFields(candidateFields,page:one,profile:p) else { return nil }; return true
}
check(rolledBack==nil && SitePrivacy.fields(one,p)==baseFields && SitePrivacy.candidateFields(one,p)==candidateFields && SitePrivacy.lessonRevision(one,profile:p)==activeBefore,"publication failure rolls back active AND retained draft")
let promotedFields:Bool?=SitePrivacy.writeLesson([one],profile:p,expected:[one:activeBefore],receipt:candidateProof,publish:{true}){
 guard SitePrivacy.promoteFields(candidateFields,page:one,profile:p) else {return nil}; return true
}
check(promotedFields==true && SitePrivacy.fields(one,p)==candidateFields && SitePrivacy.lessonVerification(one,profile:p)==candidateProof,"promotion publishes exact candidate and receipt")
private let publishedRevision=SitePrivacy.lessonRevision(one,profile:p)!
check(SitePrivacy.stageFields(baseFields,page:one,profile:p,expected:publishedRevision,previous:candidateFields) && SitePrivacy.lessonVerification(one,profile:p)==candidateProof,"later edit preserves verified receipt")
check(SitePrivacy.discardFieldDraft(one,profile:p) && SitePrivacy.candidateFields(one,p)==candidateFields && SitePrivacy.lessonVerification(one,profile:p)==candidateProof,"discard preserves verified active source")
// Source authority is part of the proof revision; unrelated listing settings are not.
let registryKey="pricovery.profiles.v1"
let savedRegistry=UserDefaults.standard.object(forKey:registryKey)
func fixtureRegistry(_ oneSession:Bool,_ oneEnabled:Bool,_ twoSession:Bool) {
    let registry:[String:Any]=["id":p.uuidString,"sources":[
        ["url":one.absoluteString,"useSession":oneSession,"enabled":oneEnabled],
        ["url":two.absoluteString,"useSession":twoSession,"enabled":true]]]
    UserDefaults.standard.set(try! JSONSerialization.data(withJSONObject:[registry]),forKey:registryKey)
}
fixtureRegistry(false,true,false)
private let oneProof=SitePrivacy.lessonRevision(one,profile:p)
private let twoProof=SitePrivacy.lessonRevision(two,profile:p)
fixtureRegistry(true,true,false)
check(SitePrivacy.lessonRevision(one,profile:p) != oneProof,"session authority invalidates exact source proof")
check(SitePrivacy.lessonRevision(two,profile:p) == twoProof,"other listing same host still valid")
private let newOne=SitePrivacy.lessonRevision(one,profile:p)
fixtureRegistry(true,true,true)
check(SitePrivacy.lessonRevision(one,profile:p)==newOne,"unrelated session authority change does not invalidate source")
fixtureRegistry(true,false,true)
check(SitePrivacy.lessonRevision(one,profile:p) != newOne,"pausing source invalidates exact proof")
if let savedRegistry { UserDefaults.standard.set(savedRegistry,forKey:registryKey) }
else { UserDefaults.standard.removeObject(forKey:registryKey) }

CLEAR
cleanup()
if failures > 0 { exit(1) }
'''
clear='''SitePrivacy.clearScopedPair(one,p)
check(SitePrivacy.rules(one,p).continuation?.manualPairEvidence==nil,"source removal clears exact manual evidence")
check(SitePrivacy.rules(one,p).continuation?.direction == .down,"source removal preserves old shared method")
check(!SitePrivacy.shouldTryPlay(one,p),"source removal revokes its muted play consent")'''
tests=tests.replace('CLEAR',clear if 'static func clearScopedPair' in storage else '')
with tempfile.TemporaryDirectory() as d:
 p=Path(d)/'scoped.swift'
 # production types declared before SitePrivacy methods
 text=h.replace('NORMALIZE',normalize).replace('STORAGE',storage)
 marker='private enum SitePrivacy {'
 text=text.replace(marker,plan+'\n'+marker)
 p.write_text(text+'\n'+tests)
 subprocess.run(['swift',str(p)],check=True)
