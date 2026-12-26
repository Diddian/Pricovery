import XCTest
@testable import Palladium

@MainActor
final class PricoveryProfileTests: XCTestCase {
    func testProfilesKeepSeparateIdentifiersAndSources() throws {
        let science = PricoveryProfile(id: UUID(), name: "Science", sources: [
            PricoverySource(url: "https://example.org/science", useSession: true)
        ])
        let anime = PricoveryProfile(id: UUID(), name: "Anime", sources: [
            PricoverySource(url: "https://example.org/anime")
        ])
        let decoded = try JSONDecoder().decode([PricoveryProfile].self, from: JSONEncoder().encode([science, anime]))
        XCTAssertEqual(decoded, [science, anime])
        XCTAssertNotEqual(decoded[0].id, decoded[1].id)
        XCTAssertTrue(decoded[0].sources[0].useSession)
        XCTAssertFalse(decoded[1].sources[0].useSession)
    }
    func testCookieScope() {
        XCTAssertTrue(PricoveryProfilePolicy.cookieMatches(host: "www.example.org", scheme: "https", domain: ".example.org", secure: true))
        XCTAssertFalse(PricoveryProfilePolicy.cookieMatches(host: "evil-example.org", scheme: "https", domain: ".example.org", secure: true))
        XCTAssertFalse(PricoveryProfilePolicy.cookieMatches(host: "a.example.org", scheme: "https", domain: "example.org", secure: false))
        XCTAssertFalse(PricoveryProfilePolicy.cookieMatches(host: "example.org", scheme: "http", domain: "example.org", secure: true))
    }
    func testProfileFeedbackNormalizesAndBoundsWeights() {
        XCTAssertEqual(PricoveryProfilePolicy.applyFeedback(["physics": 19], tags: ["Physics", " physics ", "anime"], delta: 3), ["physics": 20, "anime": 3])
        XCTAssertEqual(PricoveryProfilePolicy.applyFeedback(["physics": 3], tags: ["physics"], delta: -3), [:])
    }
    func testSourcesInterleaveWithoutDroppingItems() {
        XCTAssertEqual(PricoveryProfilePolicy.interleave([[1, 2, 3], [4], [5, 6]]), [1, 4, 5, 2, 6, 3])
        XCTAssertEqual(PricoveryProfilePolicy.interleave([[Int]]()), [])
    }
}
