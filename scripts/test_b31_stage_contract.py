from pathlib import Path
import sys
s=Path(sys.argv[1] if len(sys.argv)>1 else 'Palladium/Views/ContentView.swift').read_text()
a=s.index('    private func testFreshFetch()'); b=s.index('    private func openFreshReview()',a)
draft=s[a:b]
a=s.index('    private func checkContinuation(_ report: FeedSurvey, id: UUID, transportOnly:'); b=s.index('    private func refreshVerifiedTapes',a)
run=s[a:b]
assert 'streamLessonDraft == nil' in draft
assert 'sourceTeachingActive && !streamTransportProved' in draft
assert '.union(stageProofKeys)' in draft
assert 'transportOnly ? SitePrivacy.fields' in draft
assert 'labelProofDigest == SitePrivacy.draftDigest' in draft
assert 'outcome == .video' in run
assert 'proof.ready' in run
assert '!excluded.contains(PricoveryTeachingIdentity.mediaDigest(identity))' in run
assert run.count('stageProofKeys.formUnion') == 2
assert run.index('if transportOnly {') < run.index('if !combined {') < run.index('browserLessonReceipt = SitePrivacy.LessonVerificationReceipt')
assert 'return' in run[run.index('if transportOnly {'):run.index('if let candidate = browserLessonDraft',run.index('if transportOnly {'))]
assert 'return' in run[run.index('if !combined {'):run.index('browserLessonReceipt = SitePrivacy.LessonVerificationReceipt')]
print('12 B31 stage wiring checks passed (source assertions, not device runtime)')
