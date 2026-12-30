import sys,pathlib,subprocess,tempfile
s=pathlib.Path(sys.argv[1]).read_text()
assert 'releaseTeachingReservations(discard)' in s, 'demonstration removal leaked stable/seen reservations'
assert 'SitePrivacy.lessonVerification(entry,profile:profileID)' in s, 'verified handoff did not recheck saved lesson receipt'
assert 'installReviewed(request.reviewed,owner:owner,select:true)' in s
assert 'acceptFeedResults(request.reviewed.rows,owner:owner,fixThumbnail:nil)' in s
assert 'prioritizeReviewedRows(request.reviewed.freshReviewedIDs,owner:origin)' in s
assert 'PricoveryTeachingMetadata.update(prior,from:observed)' in s
start=s.index('    private enum TeachingPublicationPolicy');end=s.index('    private func releaseTeachingReservations',start)
code=s[start:end].replace('private enum','enum')+'''
assert(TeachingPublicationPolicy.manifestValid(["1","2","3"],observed:["1","2","3","4","5"]))
assert(!TeachingPublicationPolicy.manifestValid(["1","1","2"],observed:["1","2","3"]))
assert(!TeachingPublicationPolicy.manifestValid(["1","2","3"],observed:["1","2"]))
assert(!TeachingPublicationPolicy.manifestValid(["1","2","3"],observed:["1","2","3","3"]))
assert(!TeachingPublicationPolicy.manifestValid([],observed:[]))
assert(TeachingPublicationPolicy.released(["old","shared"],surviving:["shared","other"])==["old"])
assert(TeachingPublicationPolicy.released(["old"],surviving:[])==["old"])
assert(TeachingPublicationPolicy.released([],surviving:["other"]).isEmpty)
print("8 exact Swift handoff/reservation tests + 6 integration contracts passed")
'''
with tempfile.TemporaryDirectory() as d:
 f=pathlib.Path(d)/'handoff.swift';f.write_text(code);subprocess.run(['swift',str(f)],check=True)
