import sys, pathlib, subprocess, tempfile
p=pathlib.Path(sys.argv[1]);s=p.read_text()
assert 'Button("Confirm Teaching"' in s and 'showCaptureReview = true' in s
assert 'Button("Apply post text to Tapes"' in s and 'applyTeachingMetadata()' in s
assert 'fresh.verification(role) == expected' in s and '($0.current || exactDetail)' in s
assert 'sourceMutationIsCurrent(ticket.owner,epoch:ticket.sourceEpoch)' in s
assert 'matching.count <= 1' in s and 'clips[index] = next' in s and 'pending[index] = next' in s
assert 'guard persistProfiles(updated)' in s and 'clip = text.apply(to:clip)' in s
start=s.index('private enum LearnedMediaIdentity');end=s.index('private struct ExactMediaPair',start)
model=s[s.index('struct PricoverySource:'):s.index('struct PricoveryProfile:')]
apply=s[s.index('private extension PricoverySource.PostText'):s.index('private struct PricoveryWarmEntry:')]
actual=s[start:end].replace('private enum','enum')+apply.replace('private extension','extension');stub='''import Foundation
struct PricoveryClip: Hashable { var url:String; var title:String; var postLink:String?=nil; var accountSource:String?=nil; var isImage=false; var gallery:[PricoveryClip]?=nil; var caption:String?=nil; var labelledTitle:Bool?=nil; var labelledCaption:Bool?=nil }
enum PricoveryBookmarks { static func fingerprint(_ s:String)->String { s } }
'''
tests='''
let e=URL(string:"https://source.test/feed")!
let one=PricoveryClip(url:"https://cdn.test/a.mp4",title:"Old",postLink:"https://source.test/post/1",accountSource:e.absoluteString,caption:"Existing caption")
let observed=PricoveryClip(url:"https://cdn.test/a-new.mp4",title:"新標題",postLink:"https://source.test/post/1",labelledTitle:true)
assert(PricoveryTeachingMetadata.matches(one,observed,entry:e))
let updated=PricoveryTeachingMetadata.update(one,from:observed)
assert(updated.title=="新標題" && updated.caption==one.caption && updated.url==one.url && updated.accountSource==one.accountSource && updated.postLink==one.postLink)
var other=observed;other.postLink="https://source.test/post/2";other.url=one.url;assert(!PricoveryTeachingMetadata.matches(one,other,entry:e))
var photo=observed;photo.isImage=true;assert(!PricoveryTeachingMetadata.matches(one,photo,entry:e))
var gallery=observed;gallery.gallery=[one];assert(!PricoveryTeachingMetadata.matches(one,gallery,entry:e))
var blank=observed;blank.title="  ";assert(PricoveryTeachingMetadata.update(one,from:blank)==one)
var unlabelled=observed;unlabelled.labelledTitle=false;assert(PricoveryTeachingMetadata.update(one,from:unlabelled)==one)
var desc=observed;desc.labelledCaption=true;desc.caption="New description";assert(PricoveryTeachingMetadata.update(one,from:desc).caption=="New description")
var list=observed;list.postLink=e.absoluteString;assert(!PricoveryTeachingMetadata.matches(one,list,entry:e))
var exact=observed;exact.postLink=nil;exact.url=one.url;assert(PricoveryTeachingMetadata.matches(one,exact,entry:e))
let cover=PricoveryClip(url:"https://cdn.test/cover.jpg",title:"Old cover",postLink:one.postLink,isImage:true)
assert(PricoveryTeachingMetadata.targets([cover],observed:observed,entry:e)==[cover])
assert(PricoveryTeachingMetadata.targets([cover,one],observed:observed,entry:e)==[one])
assert(PricoveryTeachingMetadata.targets([other],observed:observed,entry:e).isEmpty)
let anotherListing=URL(string:"https://source.test/second")!
let otherHost=URL(string:"https://other.test/feed")!
assert(PricoveryTeachingMetadata.postKey(cover.postLink,entry:otherHost)==nil)
assert(PricoveryTeachingMetadata.postKey(anotherListing.absoluteString,entry:anotherListing)==nil)
var signed=exact;signed.url=one.url+"?token=fixture-token"
assert(PricoveryTeachingMetadata.matches(one,signed,entry:e))
var distinct=signed;distinct.url=one.url+"?asset=different"
assert(!PricoveryTeachingMetadata.matches(one,distinct,entry:e))
let key=PricoveryTeachingMetadata.key(one,entry:e)!
let text=[key:PricoverySource.PostText(title:"Exact title",caption:"Exact description")]
let reopened=try JSONDecoder().decode([String:PricoverySource.PostText].self,from:JSONEncoder().encode(text))
let applied=reopened[PricoveryTeachingMetadata.key(observed,entry:e)!]!.apply(to:observed)
assert(applied.title == "Exact title" && applied.caption == "Exact description" && applied.url == observed.url)
assert(reopened[PricoveryTeachingMetadata.key(other,entry:e)!] == nil)
assert(PricoverySource.PostText(title:nil,caption:"Only caption").apply(to:one).title == one.title)
print("20 Swift metadata identity, persistence and isolation assertions passed")

'''
with tempfile.TemporaryDirectory() as d:
 f=pathlib.Path(d)/'metadata.swift';f.write_text(stub+model+actual+tests);subprocess.run(['swift',str(f)],check=True)
