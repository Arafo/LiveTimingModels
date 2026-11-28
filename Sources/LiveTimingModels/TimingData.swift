import Foundation

public struct TimingData: Codable, Sendable {
    public var lines: [String: TimingDataLine]
    public var withheld: Bool?
    public var kf: Bool?
    /// Cars starting each qualifying part, keyed by part index (0 = Q1).
    public var noEntries: [Int: Int]?

    public init(lines: [String: TimingDataLine], withheld: Bool? = nil, kf: Bool? = nil, noEntries: [Int: Int]? = nil) {
        self.lines = lines
        self.withheld = withheld
        self.kf = kf
        self.noEntries = noEntries
    }

    enum CodingKeys: String, CodingKey {
        case lines = "Lines"
        case withheld = "Withheld"
        case kf = "_kf"
        case noEntries = "NoEntries"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        lines = try container.decodeIfPresent([String: TimingDataLine].self, forKey: .lines) ?? [:]
        withheld = try container.decodeIfPresent(Bool.self, forKey: .withheld)
        kf = try container.decodeIfPresent(Bool.self, forKey: .kf)
        if let array = try? container.decodeIfPresent([Int].self, forKey: .noEntries) {
            noEntries = Dictionary(uniqueKeysWithValues: array.enumerated().map { ($0.offset, $0.element) })
        } else if let indexed = try? container.decodeIfPresent([String: Int].self, forKey: .noEntries) {
            noEntries = Dictionary(uniqueKeysWithValues: indexed.compactMap { key, value in Int(key).map { ($0, value) } })
        }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(lines, forKey: .lines)
        try container.encodeIfPresent(withheld, forKey: .withheld)
        try container.encodeIfPresent(kf, forKey: .kf)
        try container.encodeIfPresent(
            noEntries.map { Dictionary(uniqueKeysWithValues: $0.map { (String($0.key), $0.value) }) },
            forKey: .noEntries
        )
    }
}

extension TimingData {
    public static var empty: Self { .init(lines: [:], withheld: nil, kf: nil, noEntries: nil) }
}

extension TimingData {
    public mutating func merge(with delta: TimingData) {
        for (car, update) in delta.lines {
            if var existing = lines[car] {
                existing.merge(with: update)
                lines[car] = existing
            } else {
                lines[car] = update
            }
        }

        if let value = delta.withheld { withheld = value }
        if let value = delta.kf { kf = value }
        if let value = delta.noEntries { noEntries = (noEntries ?? [:]).merging(value) { _, new in new } }
    }
}
