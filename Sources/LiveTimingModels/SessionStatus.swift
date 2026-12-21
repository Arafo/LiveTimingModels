import Foundation

public struct SessionStatus: Codable, Sendable {
    public var status: String?
    public var started: String?

    enum CodingKeys: String, CodingKey {
        case status = "Status"
        case started = "Started"
    }
}
