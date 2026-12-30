"""Portable actual model invalidation extraction; UIKit/AVPlayer replaced with counters.
Native route/playback still requires device acceptance."""
from pathlib import Path
import tempfile, subprocess, sys
p=Path(sys.argv[1] if len(sys.argv)>1 else "Palladium/Views/ContentView.swift")
s=p.read_text()
a=s.index("    private var sourceMutationEpochs:")
b=s.index("    private func persistSourceRegistry",a)
actual=s[a:b]
pre=r'''
import Foundation
struct PricoverySource { let url:String; let listing:String; var isEnabled=true }
struct PricoveryProfile { var sources:[PricoverySource] }
struct Clip { let id:String; let stableKey:String; let accountSource:String? }
struct Visit { let source:String }
struct Diagnostics { static func note(_ name:String,_ count:Int) {} }
enum PricoveryProfilePolicy { static func listingURL(_ page:URL)->URL? { page } }
final class Resource { var cancelled=false; var paused=0; var closed=false; var ownedWeb:Int?
 func cancel(){cancelled=true}; func pause(){paused += 1}; func close(){closed=true}; func owns(_ web:Int)->Bool {ownedWeb==web}
}
final class FakeModel {
 static func webURL(_ raw:String)->URL? { URL(string:raw) }
 var activeProfile:PricoveryProfile
 init(_ profile:PricoveryProfile){activeProfile=profile}
 var clips:[Clip]=[],pending:[Clip]=[]
 var pages:[Clip] { clips+pending }
 var correctionTasks=[URL:Resource](),cursors=[URL:Resource](),cursorOrder=[URL](),restarts=[URL]()
 var queuedRestores=Set<URL>(),restored=Set<URL>(),shadowCheckpoints=[URL:Int](),focusedCheckpoints=[URL:Int]()
 var refillMisses=[URL:Int](),discoveryStarted=[String:Double](),sourcePositions=[String:String](),reviewSites=[URL]()
 var websiteLikes=[(Clip,Visit)]()
 var pendingPairVerification:(owner:URL,profile:UUID,generation:UUID)?
 var source:URL?, browserURL:URL?, correction:Int?,pairingSeed:Clip?, originalWebsite:URL?,originalWebsiteWeb:Int?,interestWebsiteWeb:Int?,verifyOpenedLesson=false
 var selected:String?,activeID:String?,preloadTask:Resource?,validating=false,relatedAnchor:String?,relatedScanWork:Resource?,relatedScanToken=UUID(),shadowFollow:Resource?
 var stableIDs=Set<String>(),seenIDs=Set<String>(),observed=Set<String>(),rejected=Set<String>(),validatedIDs=Set<String>(),postponed=Set<String>(),learnedThisSession=Set<String>(),quickSkips=Set<String>(),engaged=Set<String>(),relatedPriority=Set<String>(),shadowRequiredTapes=Set<String>()
 var reactions=[String:Int](),directTapeProofs=[String:URL](),queuedRefillAttempt=[String:UUID](),players=[String:Resource](),imageTasks=[String:Resource](),captureJobs=[String:Resource]()
 var images=[String:Int](),firstFrames=[String:Int](),pinned=[String:URL](),playbackRoutes=[String:String](),refreshedPosters=[String:Int](),temporaryVideos=[String:URL](),frameOrder=[String]()
 var failedID:String?,selectedByUser:String?,resumePaused:String?,exploreAnchor:String?,enabled=true
 var stopped=0,activated:[String?]=[],cancelledOwners=[URL](),clearedOwners=[String]()
 func cancelRefill(_ owner:URL){cancelledOwners.append(owner)}
 func resetListings(_ owner:URL){}
 func clearWarmCache(_ owner:String){clearedOwners.append(owner)}
 func cancelAlternate(){}
 func stop(){stopped += 1;activeID=nil}
 func activate(_ id:String?){activated.append(id);activeID=id}
'''
test=r'''
func exercise(){
 let a=URL(string:"https://site.test/feed?a=1")!,b=URL(string:"https://site.test/feed?a=2")!
 let ca=Clip(id:"a",stableKey:"same",accountSource:a.absoluteString)
 let cb=Clip(id:"b",stableKey:"same",accountSource:b.absoluteString)
 let q=Clip(id:"qa",stableKey:"queued",accountSource:a.absoluteString)
 clips=[ca,cb];pending=[q]
 selected="b";activeID="b";resumePaused="b";exploreAnchor="b"
 source=a;browserURL=a;verifyOpenedLesson=true
 let other=Resource(),own=Resource(),ownCursor=Resource(),otherCursor=Resource()
 players=["a":own,"b":other];cursors=[a:ownCursor,b:otherCursor]
 stableIDs=["same","queued"];seenIDs=["a","b","qa"]
 let epoch=sourceMutationEpoch(a),otherEpoch=sourceMutationEpoch(b)
 precondition(sourceMutationIsCurrent(a,epoch:epoch))
 invalidateSource(a)
 precondition(clips.map(\.id)==["b"] && pending.isEmpty)
 precondition(selected=="b" && activeID=="b" && resumePaused=="b" && exploreAnchor=="b")
 precondition(stopped==0 && activated.isEmpty && other.paused==0 && own.paused==1)
 precondition(cursors[b]===otherCursor && !otherCursor.closed && ownCursor.closed)
 precondition(browserURL==a && source==a && verifyOpenedLesson)
 precondition(!sourceMutationIsCurrent(a,epoch:epoch) && sourceMutationIsCurrent(b,epoch:otherEpoch))
 precondition(stableIDs==["same"] && seenIDs==["b"] && cancelledOwners==[a] && clearedOwners==[a.absoluteString])
 print("PASS unrelated selection, paused intent, player, cursor, shared dedup marker, browser context and epoch")
 clips=[ca,cb];selected="a";activeID="a";resumePaused="a";players=["a":own,"b":other]
 invalidateSource(a,closeRoute:true)
 precondition(stopped==1 && activated.count==1 && selected=="b" && activeID=="b" && browserURL==nil && source==nil)
 print("PASS affected selection picks one nearest survivor; explicit source removal invalidates only its route")
 let borrowed=Resource();borrowed.ownedWeb=42;cursors[a]=borrowed;originalWebsiteWeb=42
 source=a;browserURL=a
 invalidateSource(a)
 precondition(!borrowed.closed && browserURL==a && originalWebsiteWeb==42 && cursors[a]==nil)
 print("PASS session grant detaches scanner without stopping the user-presented browser")

 activeProfile.sources.removeAll{$0.url==a.absoluteString}
 precondition(!sourceMutationIsCurrent(a,epoch:sourceMutationEpoch(a)))
 print("PASS removed source cannot publish")
 activeProfile.sources=[PricoverySource(url:a.absoluteString,listing:a.absoluteString),PricoverySource(url:b.absoluteString,listing:b.absoluteString)]
 precondition(mutableLessonScopes([a.absoluteString,b.absoluteString],excluding:a.absoluteString,profile:activeProfile)==nil)
 precondition(mutableLessonScopes([a.absoluteString,b.absoluteString],excluding:a.absoluteString,profile:activeProfile,rejectShared:false)==[a])
 print("PASS same-host distinct listings isolated; shared scope never erased")
}
}
let a="https://site.test/feed?a=1",b="https://site.test/feed?a=2"
FakeModel(.init(sources:[.init(url:a,listing:a),.init(url:b,listing:b)])).exercise()
'''
with tempfile.TemporaryDirectory() as work:
    file=Path(work)/"source.swift";file.write_text(pre+actual+test)
    swift=sys.argv[2] if len(sys.argv)>2 else "swift"
    subprocess.run([swift,str(file)],check=True)
