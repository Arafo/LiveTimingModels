import Foundation
import SWCompression
import Testing
@testable import LiveTimingModels

@Suite("Envelope")
struct EnvelopeTests {

    @Test("Envelope decodes from minimal JSON")
    func envelopeDecode() throws {
        let json = """
        {
            "Heartbeat": { "Utc": "2025-03-22T14:00:00Z" }
        }
        """.data(using: .utf8)!

        let envelope = try JSONDecoder().decode(Envelope.self, from: json)
        #expect(envelope.heartbeat != nil)
        #expect(envelope.timingData == nil)
        #expect(envelope.driverList == nil)
    }

    @Test("Envelope decodes compressed CarData.z snapshot payload")
    func envelopeDecodesCarDataZ() throws {
        let rawCarData = """
        {
            "Entries": [
                {
                    "Utc": "2026-03-22T14:00:01.000Z",
                    "Cars": {
                        "1": {
                            "Channels": {
                                "0": 11500,
                                "2": 312,
                                "3": 8,
                                "4": 100,
                                "5": 0,
                                "45": 12
                            }
                        }
                    }
                }
            ]
        }
        """.data(using: .utf8)!
        let compressed = Deflate.compress(data: rawCarData)
        let base64 = compressed.base64EncodedString()
        let json = """
        {
            "CarData.z": "\(base64)"
        }
        """.data(using: .utf8)!

        let envelope = try JSONDecoder().decode(Envelope.self, from: json)
        #expect(envelope.carDataZ?.entries.count == 1)
        #expect(envelope.carData?.entries.count == 1)
        let channels = envelope.carData?.entries.first?.cars["1"]?.channels
        #expect(channels?.rpm == 11500)
        #expect(channels?.speed == 312)
        #expect(channels?.ngear == 8)
        #expect(channels?.drs == 12)
    }
}
