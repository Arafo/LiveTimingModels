import Foundation
import LiveTimingModels
import SWCompression
import Testing

@Suite("Compressed")
struct CompressedTests {

    @Test("Clients can decode the CarData.z payload of a single feed message, outside an Envelope")
    func decodesFeedPayload() throws {
        let carData = Data(#"{"Entries":[{"Utc":"2026-12-06T13:30:00.00Z","Cars":{}}]}"#.utf8)
        let payload = try JSONEncoder().encode(Deflate.compress(data: carData).base64EncodedString())

        let decoded = try JSONDecoder().decode(Compressed<CarData>.self, from: payload).value

        #expect(decoded.entries.map(\.utc) == ["2026-12-06T13:30:00.00Z"])
    }
}
