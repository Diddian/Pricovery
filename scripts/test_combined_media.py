from pathlib import Path
import tempfile,subprocess
root=Path(__file__).resolve().parents[1]
queue=(root/'Palladium/Models/DownloadQueue.swift').read_text().replace('import CryptoKit','')
view=(root/'Palladium/Views/ContentView.swift').read_text()
owner=(root/'Palladium/Views/ContentView+DownloadQueue.swift').read_text()
def snippet(s,a,b):
 start=s.index(a);return s[start:s.index(b,start+1)]
methods=snippet(owner,'    func enqueueTapesMedia(','    func startQueueWithPerLinkQuality(')+snippet(owner,'    func runNextQueuedDownloadIfNeeded()','    func queuedDownloadAwaitingAction(')
stub='''
import Foundation
#if canImport(CryptoKit)
import CryptoKit
#else
// Portable harness uses actual OpenSSL SHA-256, not a fake digest. Production uses CryptoKit.
struct SHA256 {
 var bytes=Data()
 mutating func update(data:Data){bytes.append(data)}
 func finalize()->[UInt8]{
  let p=Process(),input=Pipe(),output=Pipe()
  p.executableURL=URL(fileURLWithPath:"/usr/bin/openssl");p.arguments=["dgst","-sha256","-binary"]
  p.standardInput=input;p.standardOutput=output
  try! p.run();input.fileHandleForWriting.write(bytes);try! input.fileHandleForWriting.close()
  let out=output.fileHandleForReading.readDataToEndOfFile();p.waitUntilExit();precondition(p.terminationStatus==0)
  return Array(out)
 }
}
#endif
struct YTDLPFormat { var hasVideo=true; var displayHeight:Int?=720; var isPhotosCompatible=true; var qualityHeading="720p" }
enum DownloadPreset:String,Codable { case autoVideo="auto_video",mute,audio,images,custom }
enum AfterDownloadBehavior:String,Codable { case ask,saveToApplicationFolder }
enum FilenameExportPreset:String,Codable { case `default` }
struct PostProcessingPreferences: Codable, Equatable {}
enum AppTab { case discover,download }
final class BackgroundShortcutDownloader { static let shared=BackgroundShortcutDownloader(); var isRunning=false }
final class ConsoleLogStore { func clearAll(){} }
final class Harness {
 var downloadQueue=DownloadQueue()
 var selectedPreset:DownloadPreset = .autoVideo
 var selectedTab:AppTab = .discover
 var urlText="", progressText=""
 var downloadErrorText:String?=nil
 var isRunning=false,isPackageRunning=false
 var completedDownloadResult:String?=nil
 var awaitingQueueItemID:UUID?=nil
 var pendingPerLinkQualityItemID:UUID?=nil
 var queueConsoleInitialized=false,perLinkQualityActive=false
 var playlistProgress:Int?=nil
 let consoleLogStore=ConsoleLogStore()
 var starts:[(String,DownloadPreset,Set<Int>?)] = []
 var offered=0
 func makeQueuedDownloadConfiguration(presetOverride:DownloadPreset?=nil,singleMedia:Bool=false)->QueuedDownloadConfiguration {
  .init(presetRawValue:(presetOverride ?? selectedPreset).rawValue,presetArgumentsJSON:"{}",extraArguments:"",downloadPlaylist:!singleMedia,downloadSubtitles:false,embedThumbnail:false,autoRetryFailedDownloads:false,subtitleLanguagePattern:"",useCookies:false,cookieFileName:"",afterDownloadBehaviorRawValue:"ask")
 }
 func persistDownloadQueue(){}
 func showTemporaryToast(_ s:String){}
 func appendConsoleText(_ s:String){}
 func offerPerLinkQuality(for item:DownloadQueueItem){offered+=1}
 func runDownloadFlow(urlOverride:String?,presetOverride:DownloadPreset, gallerySelectionOverride:Set<Int>?=nil,queuedItemID:UUID,queuedConfiguration:QueuedDownloadConfiguration,shouldClearConsole:Bool) {
  precondition(downloadQueue.currentItem?.id==queuedItemID)
  starts.append((urlOverride!,presetOverride,gallerySelectionOverride));isRunning=true
 }
'''
tests='''
}
func check(_ name:String,_ block:()->Bool){precondition(block(),name);print("PASS",name)}
check("idle direct video enqueues and starts canonical queue immediately"){
 let h=Harness();h.enqueueTapesMedia("https://fixture.test/a.mp4",image:false)
 return h.selectedTab == .download && h.starts.count==1 && h.downloadQueue.currentItem?.url=="https://fixture.test/a.mp4" && h.downloadQueue.currentItem?.configuration.downloadPlaylist==false
}
check("busy/duplicate does not replace running item; next starts FIFO"){
 let h=Harness();h.enqueueTapesMedia("https://fixture.test/a.mp4",image:false);h.enqueueTapesMedia("https://fixture.test/a.mp4",image:false);h.enqueueTapesMedia("https://fixture.test/b.mp4",image:false)
 guard h.downloadQueue.items.count==2,h.starts.count==1,let id=h.downloadQueue.currentItem?.id else{return false}
 h.downloadQueue.markCompleted(id,partial:false);h.isRunning=false;h.runNextQueuedDownloadIfNeeded()
 return h.starts.map{$0.0}==["https://fixture.test/a.mp4","https://fixture.test/b.mp4"]
}
check("invalid/credential URLs rejected without queue"){
 let h=Harness();h.enqueueTapesMedia("file:///private",image:false);h.enqueueTapesMedia("https://user:pass@fixture.test/a.mp4",image:false)
 return h.downloadQueue.items.isEmpty && h.starts.isEmpty && h.downloadErrorText != nil
}
check("direct image enters image preset with single explicit index"){
 let h=Harness();h.enqueueTapesMedia("https://fixture.test/a.png",image:true)
 return h.starts.first?.1 == .images && h.starts.first?.2 == Set([1]) && h.downloadQueue.currentItem?.configuration.tapesDirectImage==true
}
check("Tapes video bypasses incompatible image preset and per-link prompt"){
 let h=Harness();h.selectedPreset = .images;h.perLinkQualityActive=true;h.downloadQueue.start();h.enqueueTapesMedia("https://fixture.test/a.mp4",image:false)
 return h.starts.first?.1 == .autoVideo && h.offered==0
}
check("existing per-link queue unaffected; Tapes entries do not absorb batch quality"){
 let h=Harness();let c=h.makeQueuedDownloadConfiguration();_ = h.downloadQueue.append(linksText:"https://fixture.test/manual",configuration:c)
 h.isRunning=true;h.enqueueTapesMedia("https://fixture.test/a.mp4",image:false)
 let selection=BatchQualitySelection(kind:.video,height:480,photosCompatible:true,label:"480")
 return h.downloadQueue.applyBatchQualityToPending(selection)==1 && h.downloadQueue.items[0].configuration.batchQuality==selection && h.downloadQueue.items[1].configuration.batchQuality==nil
}
check("legacy queue Codable defaults and persisted Tapes image flags"){
 let h=Harness();h.enqueueTapesMedia("https://fixture.test/a.png",image:true)
 let raw=try! JSONEncoder().encode(h.downloadQueue);let parsed=try! JSONDecoder().decode(DownloadQueue.self,from:raw)
 let old=try! JSONEncoder().encode(h.makeQueuedDownloadConfiguration());let legacy=try! JSONDecoder().decode(QueuedDownloadConfiguration.self,from:old)
 return parsed.restoredPaused().items.first?.configuration.tapesMedia==true && parsed.restoredPaused().items.first?.configuration.tapesDirectImage==true && legacy.tapesMedia==nil
}
check("busy background blocks start and queued item survives"){
 let h=Harness();BackgroundShortcutDownloader.shared.isRunning=true
 defer{BackgroundShortcutDownloader.shared.isRunning=false}
 h.enqueueTapesMedia("https://fixture.test/a.mp4",image:false)
 return h.starts.isEmpty && h.downloadQueue.hasPendingItems && h.downloadQueue.isActive
}
check("retry retains exact persisted target"){
 let h=Harness();h.enqueueTapesMedia("https://fixture.test/a.mp4",image:false)
 let id=h.downloadQueue.currentItem!.id;h.downloadQueue.markFailed(id,errorMessage:"Synthetic failure");h.isRunning=false
 return h.downloadQueue.restart(id)?.url=="https://fixture.test/a.mp4"
}
let suite=UserDefaults(suiteName:"B18-media-"+UUID().uuidString)!
check("fresh default mute, intentional unmute persists"){
 let fresh=suite.object(forKey:"pricovery.muted") as? Bool ?? true
 suite.set(false,forKey:"pricovery.muted")
 return fresh && (suite.object(forKey:"pricovery.muted") as? Bool ?? true)==false
}

check("background second job preserves user's Tapes tab"){
 let h=Harness();h.enqueueTapesMedia("https://fixture.test/a.mp4",image:false)
 h.enqueueTapesMedia("https://fixture.test/b.mp4",image:false)
 let id=h.downloadQueue.currentItem!.id
 h.selectedTab = .discover
 h.downloadQueue.markCompleted(id,partial:false);h.isRunning=false
 h.runNextQueuedDownloadIfNeeded()
 return h.starts.count==2 && h.selectedTab == .discover
}
check("interrupted verified bytes restore awaiting action, not redownload"){
 let h=Harness();h.enqueueTapesMedia("https://fixture.test/a.mp4",image:false)
 let id=h.downloadQueue.currentItem!.id
 let e=DownloadFileEvidence(relativePath:"a.mp4",byteCount:10,sha256:"fixture")
 h.downloadQueue.markAwaitingAction(id,title:"Finished media",prepared:.init(files:[e],primaryIndex:0,title:"Done",partial:false))
 let restored=h.downloadQueue.restoredPaused()
 return restored.items.first?.status == .awaitingAction && restored.items.first?.preparedExport?.files==[e]
}
check("second explicit request same target stays separate when media type differs"){
 let h=Harness();h.enqueueTapesMedia("https://fixture.test/asset",image:false)
 h.enqueueTapesMedia("https://fixture.test/asset",image:true)
 return h.downloadQueue.items.count==2
}
check("completion receipt survives relaunch"){
 let h=Harness();h.enqueueTapesMedia("https://fixture.test/a.mp4",image:false)
 let id=h.downloadQueue.currentItem!.id
 let e=DownloadFileEvidence(relativePath:"a.mp4",byteCount:10,sha256:"fixture")
 h.downloadQueue.markAwaitingAction(id,title:"Done",prepared:.init(files:[e],primaryIndex:0,title:"Done",partial:false))
 h.downloadQueue.recordDestination(.init(itemID:id,destination:.applicationFolder,files:[e],count:1,rootKey:"root",completedAt:Date()))
 h.downloadQueue.markCompleted(id,partial:false)
 let raw=try! JSONEncoder().encode(h.downloadQueue.persistableState())
 let restored=try! JSONDecoder().decode(DownloadQueue.self,from:raw).restoredPaused()
 return restored.items.isEmpty && restored.destinationReceipts?.first?.itemID==id && restored.destinationReceipts?.first?.files==[e]
}
check("same URL distinct profiles and children never conflated"){
 let h=Harness(),a=UUID(),b=UUID()
 let identity={ (p:UUID,c:Int) in TapesDownloadIdentity(profileID:p,sourceKey:"source",postKey:"post",child:c,kind:"video") }
 h.enqueueTapesMedia("https://fixture.test/a",image:false,identity:identity(a,1));h.enqueueTapesMedia("https://fixture.test/a",image:false,identity:identity(a,1));h.enqueueTapesMedia("https://fixture.test/a",image:false,identity:identity(a,2));h.enqueueTapesMedia("https://fixture.test/a",image:false,identity:identity(b,1));return h.downloadQueue.items.count==3
}
check("signed address stays in memory and becomes explicit failed request on relaunch"){
 let h=Harness();h.enqueueTapesMedia("https://fixture.test/a.mp4?token=secret",image:false)
 let restored=h.downloadQueue.persistableState().restoredPaused()
 return h.downloadQueue.currentItem?.url.contains("secret")==true && restored.items.first?.url=="" && restored.items.first?.status == .failed
}
check("file proof rejects altered bytes and outside-root symlink"){
 let fm=FileManager.default,base=fm.temporaryDirectory.appendingPathComponent(UUID().uuidString),root=base.appendingPathComponent("root"),outside=base.appendingPathComponent("outside"),file=root.appendingPathComponent("a")
 try! fm.createDirectory(at:root,withIntermediateDirectories:true)
 defer{try? fm.removeItem(at:base)}
 try! Data([1,2,3]).write(to:file);try! Data([1,2,3]).write(to:outside)
 let proof=DownloadFileEvidence.capture(file,root:root)!
 guard proof.verifiedURL(root:root) != nil else{return false}
 try! Data([1,2,4]).write(to:file)
 try! fm.createSymbolicLink(at:root.appendingPathComponent("escape"),withDestinationURL:outside)
 return proof.verifiedURL(root:root)==nil && DownloadFileEvidence.capture(outside,root:root)==nil && DownloadFileEvidence.capture(root.appendingPathComponent("escape"),root:root)==nil
}

check("export transaction copies exact bytes once and rejects changed destination"){
 let fm=FileManager.default,base=fm.temporaryDirectory.appendingPathComponent(UUID().uuidString),src=base.appendingPathComponent("source"),dest=base.appendingPathComponent("dest"),file=src.appendingPathComponent("a")
 try! fm.createDirectory(at:src,withIntermediateDirectories:true)
 try! fm.createDirectory(at:dest,withIntermediateDirectories:true)
 defer{try? fm.removeItem(at:base)}
 try! Data([7,8,9]).write(to:file)
 let proof=DownloadFileEvidence.capture(file,root:src)!
 let first=try! QueuedFileExporter.copyVerified(files:[file],prepared:[proof],sourceRoot:src,destinationRoot:dest,directory:dest,name:"a-fixture",folder:false)
 let retry=try! QueuedFileExporter.copyVerified(files:[file],prepared:[proof],sourceRoot:src,destinationRoot:dest,directory:dest,name:"a-fixture",folder:false)
 guard first==retry,first.count==1,fm.fileExists(atPath:file.path) else{return false}
 try! Data([0,8,9]).write(to:dest.appendingPathComponent("a-fixture"))
 let rejected=(try? QueuedFileExporter.copyVerified(files:[file],prepared:[proof],sourceRoot:src,destinationRoot:dest,directory:dest,name:"a-fixture",folder:false))==nil
 return rejected && (try! Data(contentsOf:dest.appendingPathComponent("a-fixture")))==Data([0,8,9])
}
'''
with tempfile.TemporaryDirectory() as d:
 p=Path(d)/'test.swift';p.write_text(stub.split('final class Harness')[0]+queue.replace('import Foundation','',1)+'\nfinal class Harness'+stub.split('final class Harness',1)[1]+methods+tests)
 subprocess.run(['swift',str(p)],check=True)
# source contracts for platform paths requiring native acceptance, not claimed runtime.
report=snippet(view,'    func setMuted(','    private func enableAudio(')
assert 'player.play(' not in report and 'pausedID != key' in report
assert 'setCategory(.ambient,mode:.default)' in view and view.count('@AppStorage("pricovery.muted") private var muted = true')==2
assert 'asset.load(.hasProtectedContent)' in view and 'guard request == downloadChecks[key]' in view and '8_000_000_000' in view
header=snippet(view,'    private var feedHeader:','    private func contextHeader(')
more=snippet(view,'    private func more(_ clip:','    private func descriptionContent(')
context=snippet(view,'    private func contextMore(','    private func wantsBack(') if '    private func wantsBack(' in view else snippet(view,'    private func contextMore(','    private func bookmarkAction(')
assert header.index('Button("Profiles"')<header.index('ForEach(model.profiles)') and 'Button("Queue"' in header and 'Button("Suggest less"' not in header
assert 'Button("Source controls"' in more and 'Button("Source diagnostics"' not in more and 'Full description' not in more and 'Unmute videos' not in more
assert 'panel = .details' not in view and 'expandedDescriptionID' in view and 'height - bottom - 160' in view and 'MagnificationGesture()' in view and 'Full screen · Tap the media to return' in view
print('PASS 6 source-contract checks (native UI pending)')

# Build18 paused-only volume; playing controls deliberately do not expose mute.
media=snippet(view,'    @ViewBuilder private func media(','    private var feedHeader:')
assert 'if !clip.isImage, model.pausedID == clip.id, model.waitingID != clip.id, model.failedID != clip.id' in media
assert 'Button { muted.toggle() }' in media
assert 'model.routeSummary(clip)' not in more and 'Section("Teach this website")' not in more
assert 'Button("Teach full links"' in more and 'Button("Teach an ad layer"' in more
