import Foundation

public struct Envelope: Codable, Sendable {
    public let heartbeat: Heartbeat?
    public let extrapolatedClock: ExtrapolatedClock?
    public let topThree: TopThree?
    public let timingStats: TimingStats?
    public let timingAppData: TimingAppData?
    public let weatherData: WeatherData?
    public let trackStatus: TrackStatus?
    public let driverList: DriverList?
    public let raceControlMessages: RaceControlMessages?
    public let sessionInfo: SessionInfo?
    public let sessionData: SessionData?
    public let sessionStatus: SessionStatus?
    public let lapCount: LapCount?
    public let timingData: TimingData?
    public let teamRadio: TeamRadio?
    public let tyreStintSeries: TyreStintSeries?
    public let championshipPrediction: ChampionshipPrediction?
    public let pitStopSeries: PitStopSeries?
    public let pitLaneTimeCollection: PitLaneTimeCollection?
    private let rawCarData: CarData?
    private let compressedCarData: Compressed<CarData>?
    public var carData: CarData? { rawCarData ?? compressedCarData?.value }
    public let position: PositionData?
    private let compressedPosition: Compressed<PositionZ.Payload>?
    public var positionZ: PositionZ? {
        compressedPosition.map { PositionZ(position: $0.value.position) }
    }

    enum CodingKeys: String, CodingKey {
        case heartbeat = "Heartbeat"
        case extrapolatedClock = "ExtrapolatedClock"
        case topThree = "TopThree"
        case timingStats = "TimingStats"
        case timingAppData = "TimingAppData"
        case weatherData = "WeatherData"
        case trackStatus = "TrackStatus"
        case driverList = "DriverList"
        case raceControlMessages = "RaceControlMessages"
        case sessionInfo = "SessionInfo"
        case sessionData = "SessionData"
        case sessionStatus = "SessionStatus"
        case lapCount = "LapCount"
        case timingData = "TimingData"
        case teamRadio = "TeamRadio"
        case tyreStintSeries = "TyreStintSeries"
        case championshipPrediction = "ChampionshipPrediction"
        case pitStopSeries = "PitStopSeries"
        case pitLaneTimeCollection = "PitLaneTimeCollection"
        case rawCarData = "CarData"
        case compressedCarData = "CarData.z"
        case position = "Position"
        case compressedPosition = "Position.z"
    }
}
