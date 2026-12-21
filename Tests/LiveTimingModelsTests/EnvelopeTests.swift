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
        #expect(envelope.carData?.entries.count == 1)
        let channels = envelope.carData?.entries.first?.cars["1"]?.channels
        #expect(channels?.rpm == 11500)
        #expect(channels?.speed == 312)
        #expect(channels?.ngear == 8)
        #expect(channels?.drs == 12)

        let encoded = try JSONEncoder().encode(envelope)
        let topics = try JSONDecoder().decode([String: String].self, from: encoded)
        #expect(topics.count == 1)
        let payload = try #require(topics["CarData.z"])
        let data = try #require(Data(base64Encoded: payload))
        let decoded = try JSONDecoder().decode(CarData.self, from: Deflate.decompress(data: data))
        #expect(decoded.entries.first?.cars["1"]?.channels.speed == 312)
    }

    @Test("Plain telemetry takes precedence when both keys are present")
    func plainCarDataWins() throws {
        let compressed = Deflate.compress(data: Data(#"{"Entries":[]}"#.utf8)).base64EncodedString()
        let json = """
        {"CarData":{"Entries":[{"Utc":"plain","Cars":{}}]},"CarData.z":"\(compressed)"}
        """
        let envelope = try JSONDecoder().decode(Envelope.self, from: Data(json.utf8))
        #expect(envelope.carData?.entries.first?.utc == "plain")
    }

    @Test("Position.z supports snapshots and standalone updates")
    func positionZ() throws {
        let raw = Data(#"{"Position":[{"Timestamp":"now"}]}"#.utf8)
        let compressed = Deflate.compress(data: raw).base64EncodedString()
        let decoder = JSONDecoder()
        for data in [raw, try JSONEncoder().encode(compressed)] {
            let update = try decoder.decode(PositionZ.self, from: data)
            #expect(update.position.first?.timestamp == "now")
        }

        let json = try JSONEncoder().encode(["Position.z": compressed])
        let envelope = try decoder.decode(Envelope.self, from: json)
        #expect(envelope.positionZ?.position.first?.timestamp == "now")
        let encoded = try JSONEncoder().encode(envelope)
        let topics = try decoder.decode([String: String].self, from: encoded)
        #expect(topics["Position.z"] != nil)
    }

    @Test("Malformed compressed data reports its topic", arguments: ["!", "AA=="])
    func malformedPayload(payload: String) throws {
        let json = try JSONEncoder().encode(["CarData.z": payload])
        do {
            _ = try JSONDecoder().decode(Envelope.self, from: json)
            Issue.record("Expected invalid telemetry to fail decoding")
        } catch DecodingError.dataCorrupted(let context) {
            #expect(context.codingPath.last?.stringValue == "CarData.z")
        }
    }

    @Test("Envelope decodes the SessionStatus topic from a snapshot")
    func envelopeDecodesSessionStatus() throws {
        let json = """
        {
            "SessionStatus": { "Status": "Aborted", "Started": "Started" }
        }
        """.data(using: .utf8)!

        let envelope = try JSONDecoder().decode(Envelope.self, from: json)
        #expect(envelope.sessionStatus?.status == "Aborted")
        #expect(envelope.sessionStatus?.started == "Started")
    }

    @Test("SessionStatus decodes when the feed omits Started")
    func sessionStatusDecodesWithoutStarted() throws {
        let json = Data(#"{ "Status": "Inactive" }"#.utf8)

        let sessionStatus = try JSONDecoder().decode(SessionStatus.self, from: json)
        #expect(sessionStatus.status == "Inactive")
        #expect(sessionStatus.started == nil)
    }

    @Test("SessionStatus is a known topic, so clients can route its feed messages")
    func sessionStatusTopic() {
        #expect(Topic(rawValue: "SessionStatus") == .sessionStatus)
    }
}
