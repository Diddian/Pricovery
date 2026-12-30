import sys, pathlib, subprocess, tempfile
p=pathlib.Path(sys.argv[1]);s=p.read_text()
assert 'Button("Done") { finishTeachingMetadata() }' in s, 'Done previously discarded verified metadata'
assert 'let title=actual(.title,expected:titleProof)' in s and '$0.current && $0.visible' in s
assert 'ticket.profile==profileID,ticket.generation==generation,browserOwner==ticket.owner' in s
assert 'matching.count==1' in s and 'clips[index]=next' in s and 'pending[index]=next' in s
start=s.index('private enum LearnedMediaIdentity');end=s.index('private struct ExactMediaPair',start)
actual=s[start:end].replace('private enum','enum');stub='''import Foundation
struct PricoveryClip: Equatable { var url:String; var title:String; var postLink:String?=nil; var accountSource:String?=nil; var isImage=false; var gallery:[PricoveryClip]?=nil; var caption:String?=nil; var labelledTitle:Bool?=nil; var labelledCaption:Bool?=nil }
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
print("10 actual metadata identity/preservation Swift assertions passed; 4 integration contracts passed")
'''
with tempfile.TemporaryDirectory() as d:
 f=pathlib.Path(d)/'metadata.swift';f.write_text(stub+actual+tests);subprocess.run(['swift',str(f)],check=True)
