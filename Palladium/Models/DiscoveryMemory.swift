import Foundation

/// Only portable behaviours cross website boundaries. Store no host, selector,
/// resource, account or permission in these scores.
enum DiscoveryRoute: String, CaseIterable, Codable {
    case player, post, attribute, link, metadata, request

    var title: String {
        switch self {
        case .player: return "Video player"
        case .post: return "Full post"
        case .attribute: return "Video attribute"
        case .link: return "Media link"
        case .metadata: return "Page metadata"
        case .request: return "Media request"
        }
    }

    static func classify(method: String?, evidence: String?, linked: Bool) -> Self {
        if linked { return .post }
        if let method, method.hasPrefix("resource:"),
           let field = method.split(separator:":").dropFirst().first,
           let route = Self(rawValue:String(field)) { return route }
        switch evidence {
        case "Image with video attribute", "Taught video attribute": return .attribute
        case "Direct media link": return .link
        case "Page metadata": return .metadata
        case "Player request", "Media request": return .request
        default: return .player
        }
    }
}

struct DiscoveryMemory: Codable, Equatable {
    private(set) var scores: [DiscoveryRoute:Int] = [:]
    private(set) var motions: [String:Int] = [:]
    private static let directions = ["down","right","left","next","up"]
    private static func key(_ profile: UUID) -> String { "pricovery.discovery.v1." + profile.uuidString }

    static func load(_ profile: UUID, from prefs: UserDefaults = .standard) -> Self {
        guard let data = prefs.data(forKey:key(profile)),
              let value = try? JSONDecoder().decode(Self.self,from:data) else { return Self() }
        return value
    }

    static func clear(_ profile: UUID, from prefs: UserDefaults = .standard) {
        prefs.removeObject(forKey:key(profile))
    }

    static func remember(_ routes: Set<DiscoveryRoute>, direction: String?, profile: UUID,
                         in prefs: UserDefaults = .standard) {
        var memory = load(profile,from:prefs)
        for route in routes { memory.scores[route] = min(20, memory.scores[route,default:0] + 1) }
        if let direction, directions.contains(direction) {
            memory.motions[direction] = min(20, memory.motions[direction,default:0] + 1)
        }
        if let data = try? JSONEncoder().encode(memory) { prefs.set(data,forKey:key(profile)) }
    }

    var ranked: [DiscoveryRoute] {
        DiscoveryRoute.allCases.sorted { scores[$0,default:0] > scores[$1,default:0] }
    }

    var preferredDirection: String? {
        Self.directions.filter { motions[$0,default:0] > 0 }.max { motions[$0,default:0] < motions[$1,default:0] }
    }
}
