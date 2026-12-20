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
    public let lapCount: LapCount?
    public let timingData: TimingData?
    public let teamRadio: TeamRadio?
    public let tyreStintSeries: TyreStintSeries?
    public let championshipPrediction: ChampionshipPrediction?
    public let pitStopSeries: PitStopSeries?
    public let pitLaneTimeCollection: PitLaneTimeCollection?
    public let carData: CarData?
    public let carDataZ: CarData?
    public let position: PositionData?
    public let positionZ: PositionZ?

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
        case lapCount = "LapCount"
        case timingData = "TimingData"
        case teamRadio = "TeamRadio"
        case tyreStintSeries = "TyreStintSeries"
        case championshipPrediction = "ChampionshipPrediction"
        case pitStopSeries = "PitStopSeries"
        case pitLaneTimeCollection = "PitLaneTimeCollection"
        case carData = "CarData"
        case carDataZ = "CarData.z"
        case position = "Position"
        case positionZ = "Position.z"
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        heartbeat = try container.decodeIfPresent(Heartbeat.self, forKey: .heartbeat)
        extrapolatedClock = try container.decodeIfPresent(ExtrapolatedClock.self, forKey: .extrapolatedClock)
        topThree = try container.decodeIfPresent(TopThree.self, forKey: .topThree)
        timingStats = try container.decodeIfPresent(TimingStats.self, forKey: .timingStats)
        timingAppData = try container.decodeIfPresent(TimingAppData.self, forKey: .timingAppData)
        weatherData = try container.decodeIfPresent(WeatherData.self, forKey: .weatherData)
        trackStatus = try container.decodeIfPresent(TrackStatus.self, forKey: .trackStatus)
        driverList = try container.decodeIfPresent(DriverList.self, forKey: .driverList)
        raceControlMessages = try container.decodeIfPresent(RaceControlMessages.self, forKey: .raceControlMessages)
        sessionInfo = try container.decodeIfPresent(SessionInfo.self, forKey: .sessionInfo)
        sessionData = try container.decodeIfPresent(SessionData.self, forKey: .sessionData)
        lapCount = try container.decodeIfPresent(LapCount.self, forKey: .lapCount)
        timingData = try container.decodeIfPresent(TimingData.self, forKey: .timingData)
        teamRadio = try container.decodeIfPresent(TeamRadio.self, forKey: .teamRadio)
        tyreStintSeries = try container.decodeIfPresent(TyreStintSeries.self, forKey: .tyreStintSeries)
        championshipPrediction = try container.decodeIfPresent(ChampionshipPrediction.self, forKey: .championshipPrediction)
        pitStopSeries = try container.decodeIfPresent(PitStopSeries.self, forKey: .pitStopSeries)
        pitLaneTimeCollection = try container.decodeIfPresent(PitLaneTimeCollection.self, forKey: .pitLaneTimeCollection)
        let decodedCarData = try container.decodeIfPresent(CarData.self, forKey: .carData)
        let decodedCarDataZ = try container.decodeIfPresent(CarData.self, forKey: .carDataZ)
        carDataZ = decodedCarDataZ
        carData = decodedCarData ?? decodedCarDataZ
        position = try container.decodeIfPresent(PositionData.self, forKey: .position)
        positionZ = try container.decodeIfPresent(PositionZ.self, forKey: .positionZ)
    }
}
