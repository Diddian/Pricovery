"""Exact source integration gates; native fixture is separate, not implied by this script."""
import pathlib,subprocess,sys
source=pathlib.Path(sys.argv[1] if len(sys.argv)>1 else 'Palladium/Views/ContentView.swift').read_text()
baseline=pathlib.Path(sys.argv[2]).read_text() if len(sys.argv)>2 else subprocess.check_output(['git','show','44f92e5:Palladium/Views/ContentView.swift'],text=True)
def section(s,a,b):return s.split(a,1)[1].split(b,1)[0]
checks={
 'both pairing entry points': 'Button("Pair with video"' in source and 'Button("Teach Site")' in source and source.count('SnapshotPairPicker(snapshot:snapshot)')==2,
 'confirmed actual matching video before final Teach': 'FeedPairPolicy.match(poster:poster,video:candidate.clip,actual:actual,entry:snapshot.entry)' in source and 'result == .video' in source and 'confirmedThumbnailGroup:confirmed' in source,
 'pair not unrelated autoplay': 'a == b || (PricoveryTeachingIdentity.post(a) != nil' in source and 'poster.url != actual.absoluteString' in source and 'snapshot.contains(poster,candidate)' in source and 'manualPairEvidence' in source,
 'pair follows structural card identity': 'plan.explicitThumbnailPair = true' in source and 'pairMatches(cardLink(node))' in source and 'postIdentity:pairedOwners.contains(raw)' in source,
 'only new taught scanner uses paired replay': 'pairedReplay: Bool = false' in source and 'pairedReplay:taughtReplay' in source and 'scanner.taughtReplay = learned?.taughtFeed == true' in source,
 'actual request/settle/observe, no false exhausted': 'static let taughtScrollScript' in source and 'await settle(web)' in source and 'm.node.scrollTop-m.before' in source and 'observe?(movedAtLeastOnce ? .stalled : .noSafeAdvance,1)' in source,
 'observed attempts and actual playback separate': 'state.counts[.advanceAttempt' in source and 'state.counts[.observedMedia' in source and 'state.counts[.validated' in source and 'state.counts[.playable' in source,
 'warm metadata limit three, profile and source hashes': 'pricovery.warm.v1." + profileID.uuidString' in source and 'Array(entries.suffix(3))' in source and 'PricoveryBookmarks.fingerprint(raw)' in source,
 'warm seen/demo/expiry filtered and original player revalidates': 'now.timeIntervalSince(item.saved) < 7*24*3600' in source and 'library?.recent(key:clip.stableKey,profile:profileID) != true' in source and 'PricoveryTeachingIdentity.excludes(clip,source.demonstrationKeys ?? [])' in source and 'if !rows.isEmpty { append(rows); Diagnostics.note("warm.restored",rows.count) }' in source,
 'warm invalidated on disable/remove/session/view/reject': source.count('clearWarmCache(source.url)')>=3 and 'removeWarmItem(clip)' in source and 'self.removeWarmItem(candidate)' in source,
 'warm restored only on startup; explicit refresh clears generation': 'if !manual { restoreWarmItems() }' in source and 'resetFeed() // New generation' in source and 'endCursors()' in source,
}
for a,b in [('struct PricoverySource:','enum PricoveryProfilePolicy'),('func discover(_ text:','func refresh(busy:'),('private func fetch(_ url:','private func order(_ clips:'),('func startBrowserFeed(_ request:','func acceptFeedResults('),('func rememberLesson(_ page:','func applyLessonEdit('),('static let advanceScript = #"""','"""#')]:
 previous=section(baseline,a,b)
 # One intentional truthful diagnostic change: unknown extractor state is not
 # confirmed end. All old fetch logic and pagination behavior otherwise exact.
 if a.startswith('private func fetch'):
  previous=previous.replace('else if response?.more != true { report(url,.extractorEnd) }','else if response?.more == false { report(url,.extractorEnd) }')
 # Owner-authorized #18 control teaching adds one backward-compatible optional
 # source-owned structural locator. Compare every preexisting source field exactly.
 if a == 'struct PricoverySource:':
  previous=previous.replace('    var demonstrationKeys: Set<String>? = nil\n','    var demonstrationKeys: Set<String>? = nil\n    // Only structural control paths; owned by this exact profile/source. Never a click permission.\n    var interestControls: [String:String]? = nil\n')
 if a.startswith('func startBrowserFeed'):
  previous=previous.replace('hits.insert(request.reviewed.focus.stableKey)','hits.insert(request.reviewed.focus.id+"|"+request.reviewed.focus.stableKey)').replace('hits.insert($0.stableKey)','hits.insert($0.id+"|"+$0.stableKey)')
 checks['unchanged old path '+a.split('(')[0]]=section(source,a,b)==previous
for name,passed in checks.items():print(('PASS ' if passed else 'FAIL ')+name)
if not all(checks.values()):sys.exit(1)
