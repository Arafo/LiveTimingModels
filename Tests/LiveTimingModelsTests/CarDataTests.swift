import Testing
@testable import LiveTimingModels

@Suite("CarData")
struct CarDataTests {

    @Test("Merging keeps every timestamped reading of the batch, so clients can interpolate between them")
    func mergeKeepsWholeBatch() {
        var carData = CarData(entries: [entry(at: "2026-12-06T13:30:00.00Z", speed: 270)])

        carData.merge(with: CarData(entries: [
            entry(at: "2026-12-06T13:30:01.00Z", speed: 280),
            entry(at: "2026-12-06T13:30:01.25Z", speed: 290),
            entry(at: "2026-12-06T13:30:01.50Z", speed: 300),
        ]))

        #expect(carData.entries.map(\.utc) == [
            "2026-12-06T13:30:01.00Z",
            "2026-12-06T13:30:01.25Z",
            "2026-12-06T13:30:01.50Z",
        ])
        #expect(carData.entries.map { $0.cars["1"]?.channels.speed } == [280, 290, 300])
    }

    @Test("Each batch replaces the previous one, so state never grows over a session")
    func mergeReplacesPreviousBatch() {
        var carData = CarData.empty

        for second in 0..<5 {
            carData.merge(with: CarData(entries: [
                entry(at: "2026-12-06T13:30:0\(second).00Z", speed: 200 + second),
                entry(at: "2026-12-06T13:30:0\(second).50Z", speed: 200 + second),
            ]))
        }

        #expect(carData.entries.map(\.utc) == ["2026-12-06T13:30:04.00Z", "2026-12-06T13:30:04.50Z"])
    }

    @Test("A message without readings keeps the last known telemetry instead of blanking it")
    func mergeWithEmptyBatchKeepsReadings() {
        var carData = CarData(entries: [entry(at: "2026-12-06T13:30:00.00Z", speed: 270)])

        carData.merge(with: .empty)

        #expect(carData.entries.map(\.utc) == ["2026-12-06T13:30:00.00Z"])
    }

    private func entry(at utc: String, speed: Int) -> CarDataEntry {
        CarDataEntry(utc: utc, cars: ["1": CarDataEntryCar(channels: CarDataEntryCarChannel(speed: speed))])
    }
}
