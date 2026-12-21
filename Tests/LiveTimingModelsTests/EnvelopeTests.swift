import Foundation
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
