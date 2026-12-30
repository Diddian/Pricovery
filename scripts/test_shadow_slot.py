"""Compile and exercise the production Swift ownership and selection types."""
import pathlib
import subprocess
import tempfile

source = pathlib.Path("Palladium/Views/ContentView.swift").read_text()
start = source.index("private struct PricoveryShadowSlot {")
end = source.index("// Source-local validated inventory", start)
policy = source[start:end].replace("private struct", "struct")
fixture = r"""
func check(_ condition: Bool, _ label: String) {
    precondition(condition, label)
    print("PASS", label)
}

var slot = PricoveryShadowSlot()
let scheduled = (0..<7).map { _ in slot.enqueue(explicit:false) }
let explicitOne = slot.enqueue(explicit:true)
let explicitTwo = slot.enqueue(explicit:true)
check(slot.claim(explicitOne,browserBorrowed:true) == nil,"borrowed website retains its only page")
check(slot.claim(explicitTwo,browserBorrowed:false) == nil,"explicit requests keep arrival order")
guard let first = slot.claim(explicitOne,browserBorrowed:false) else { fatalError("missing first lease") }
check(slot.claim(explicitTwo,browserBorrowed:false) == nil,"a live lease blocks concurrent claims")
slot.abandon(explicitOne)
check(!slot.isIdle,"removing a request cannot release a live lease")
check(slot.release(first),"owner releases once")
guard let second = slot.claim(explicitTwo,browserBorrowed:false) else { fatalError("missing second lease") }
check(!slot.release(first) && !slot.isIdle,"stale worker cannot release its replacement")
check(slot.release(second),"explicit work completes ahead of refills")
slot.abandon(scheduled[3])
for (index, request) in scheduled.enumerated() where index != 3 {
    guard let lease = slot.claim(request,browserBorrowed:false) else { fatalError("lost refill order") }
    check(slot.release(lease),"eligible source \(index + 1) gets a turn")
}
check(slot.isIdle && slot.claim(scheduled[3],browserBorrowed:false) == nil,"canceled source stays canceled")

let profile = UUID(), generation = UUID()
let selection = PricoveryTapeSelection(profile:profile,generation:generation,id:"A",resource:"video-a",revision:4)
check(selection.matches(profile:profile,generation:generation,id:"A",resource:"video-a",revision:4),"exact tape matches")
check(!selection.matches(profile:UUID(),generation:generation,id:"A",resource:"video-a",revision:4),"profile switch rejects stale work")
check(!selection.matches(profile:profile,generation:UUID(),id:"A",resource:"video-a",revision:4),"refresh with same tape ID rejects stale work")
check(!selection.matches(profile:profile,generation:generation,id:"A",resource:"video-b",revision:4),"same gallery ID with another resource rejects stale work")
check(!selection.matches(profile:profile,generation:generation,id:"A",resource:"video-a",revision:6),"returning to the same tape cannot reopen an older request")
"""
refill_start = source.index("private struct FeedRefillWindow:")
refill_end = source.index("private enum FeedRefillPhase:", refill_start)
refill = source[refill_start:refill_end].replace("private struct", "struct")
observations = r"""
var measured: [String:Int] = [:]
func observe(_ name: String, _ condition: Bool) { measured[name] = condition ? 1 : 0 }

var probe = PricoveryShadowSlot()
let sources = (0..<7).map { _ in probe.enqueue(explicit:false) }
let action = probe.enqueue(explicit:true)
observe("borrowed_claim", probe.claim(action,browserBorrowed:true) != nil)
let active = probe.claim(action,browserBorrowed:false)!
observe("overlapping_claim", probe.claim(sources[0],browserBorrowed:false) != nil)
probe.release(active)
let next = probe.claim(sources[0],browserBorrowed:false)!
observe("stale_release", probe.release(active))
probe.release(next)
var served = 1
for source in sources.dropFirst() {
    if let lease = probe.claim(source,browserBorrowed:false) {
        served += 1
        probe.release(lease)
    }
}
measured["sources_served"] = served

observe("current_selection", selection.matches(profile:profile,generation:generation,id:"A",resource:"video-a",revision:4))
observe("cross_profile", selection.matches(profile:UUID(),generation:generation,id:"A",resource:"video-a",revision:4))
observe("stale_generation", selection.matches(profile:profile,generation:UUID(),id:"A",resource:"video-a",revision:4))
observe("different_resource", selection.matches(profile:profile,generation:generation,id:"A",resource:"video-b",revision:4))
observe("returned_selection", selection.matches(profile:profile,generation:generation,id:"A",resource:"video-a",revision:8))

let owners = (0..<7).map { URL(string:"https://site\($0).fixture.test/feed")! }
var rounds = FeedRefillRounds()
observe("early_round", rounds.offer(owners[0],anchor:"earlier",window:.init(playable:10),owners:owners))
observe("low_water_round", rounds.offer(owners[0],anchor:"low",window:.init(playable:9),owners:owners))
measured["round_sources"] = rounds.pending.count
for owner in owners { rounds.consume(owner) }
observe("tail_round", rounds.offerTail("last",owners:owners))
measured["append_only_sources"] = rounds.tailPending.count
for owner in owners { rounds.consume(owner) }
observe("duplicate_tail", rounds.offerTail("last",owners:owners))
measured["pending_after_consumption"] = rounds.pending.count + rounds.tailPending.count
_ = rounds.offerTail("interrupted",owners:owners)
let interrupted = rounds.consume(owners[0])!
rounds.resume(interrupted)
observe("resumed_tail_mode", rounds.consume(owners[0])?.appendOnly == true)
rounds.clear()
rounds.resume(interrupted)
observe("stale_refill_restored", rounds.pending.contains(owners[0]))

let json = try JSONSerialization.data(withJSONObject:measured,options:[.sortedKeys])
print("OBSERVATIONS " + String(decoding:json,as:UTF8.self))
"""
with tempfile.TemporaryDirectory() as work:
    app = pathlib.Path(work) / 'ShadowSlot.swift'
    app.write_text('import Foundation\n' + policy + refill + fixture + observations)
    subprocess.run(['swift', str(app)], check=True)
