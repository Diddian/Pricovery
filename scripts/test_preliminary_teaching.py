"""Read exact Swift integration and execute the real Candidate identity model on synthetic fixture URLs."""
import pathlib, subprocess, sys, tempfile
source = pathlib.Path(sys.argv[1] if len(sys.argv)>1 else 'Palladium/Views/ContentView.swift').read_text()
approve = source.split('private func approve(_ report: FeedSurvey',1)[1].split('private func cancelSearch()',1)[0]
review = source.split('private struct PricoveryFeedReview:',1)[1].split('private struct PricoveryBrowserView:',1)[0]
trial = source.split('private final class PricoverySourceTrial:',1)[1].split('private struct PricoveryFeedReview:',1)[0]
checks = {
 'separate explicit controls': 'openPairStage()' in review and 'save(.teach,pairs:pairs)' in review and 'save(.add)' in review,
 'teach hands off without demonstration import': 'if purpose == .teach' in approve and 'demonstrationKeys:demonstration' in approve and 'commitVerifiedTeaching(entry:clean' in approve and 'batch.testedAssets.count>=5' in source,
 'preview must be verified': 'canSave || (purpose == .teach && !pairs.isEmpty)' in review and 'checked == row.id' in review and 'result == .video' in source and 'canSave && pairPoster == nil' in review,
 'session/play scoped to explicit review': 'SitePrivacy.setTryPlay(play,page:entry,profile:profile)' in source and 'session:candidate.session' in source,
 'independent no post/media aliases': 'demonstrationPosts.contains(row.canonicalPost)' in trial and 'demonstrationMedia.contains(row.mediaKey)' in trial and 'demonstrationMedia.contains(resolved)' in trial,
 'explicit bounded result not green': 'Full continuation is not verified.' in trial,
 'cancellation and profile isolation': 'if new != profileID { cancelSearch(); trials.stop(clear:true); dismiss() }' in source,
}
for name, passed in checks.items(): print(('PASS ' if passed else 'FAIL ')+name)
if not all(checks.values()): sys.exit(1)
candidate = 'struct Candidate: Decodable {' + trial.split('struct Candidate: Decodable {',1)[1].split('\n    struct Snapshot:',1)[0]
fixture = '''import Foundation
struct PricoveryBookmarks { static func fingerprint(_ s:String)->String { s } }
'''+candidate+'''
func row(_ post:String,_ url:String)->Candidate {
  Candidate(id:1,url:URL(string:url)!,method:"resource:player:mp4:abc",host:"clips.test",post:post,playing:true)
}
let learned = row("id:alpha","https://clips.test/a.mp4?token=old")
assert(learned.canonicalPost == row("post:/shorts/alpha","https://clips.test/b.mp4").canonicalPost)
assert(learned.canonicalPost == row("post:/watch?v=alpha","https://clips.test/b.mp4").canonicalPost)
assert(learned.canonicalPost != row("post:/shorts/beta","https://clips.test/b.mp4").canonicalPost)
assert(learned.mediaKey == row("id:beta","https://clips.test/a.mp4?token=new").mediaKey)
assert(learned.mediaKey != row("id:beta","https://clips.test/b.mp4").mediaKey)
print("PASS 5 actual Swift identity checks")
'''
with tempfile.TemporaryDirectory() as temp:
 file=pathlib.Path(temp)/'fixture.swift'; file.write_text(fixture)
 subprocess.run(['swift',str(file)],check=True)
