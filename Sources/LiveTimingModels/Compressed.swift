import Foundation
import SWCompression

/// A .z topic can arrive as Base64-encoded raw DEFLATE or as an expanded JSON object.
public struct Compressed<Value: Codable & Sendable>: Codable, Sendable {
    public let value: Value
    private let wasCompressed: Bool

    public init(from decoder: any Decoder) throws {
        let container = try decoder.singleValueContainer()
        guard let string = try? container.decode(String.self) else {
            value = try container.decode(Value.self)
            wasCompressed = false
            return
        }

        guard let data = Data(base64Encoded: string) else {
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "Invalid Base64 payload.")
        }

        do {
            let json = try Deflate.decompress(data: data)
            value = try JSONDecoder().decode(Value.self, from: json)
            wasCompressed = true
        } catch {
            throw DecodingError.dataCorrupted(.init(
                codingPath: decoder.codingPath,
                debugDescription: "Failed to decode compressed JSON payload.",
                underlyingError: error
            ))
        }
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        if wasCompressed {
            let json = try JSONEncoder().encode(value)
            try container.encode(Deflate.compress(data: json).base64EncodedString())
        } else {
            try container.encode(value)
        }
    }
}
