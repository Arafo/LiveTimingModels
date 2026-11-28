import Foundation
import Testing
@testable import LiveTimingModels

@Suite("TimingData")
struct TimingDataTests {

    private func decode(_ json: String) throws -> TimingData {
        try JSONDecoder().decode(TimingData.self, from: Data(json.utf8))
    }

    @Test("NoEntries decodes from the snapshot array")
    func noEntriesFromArray() throws {
        let data = try decode(#"{"Lines":{},"NoEntries":[20,15,10]}"#)

        #expect(data.noEntries == [0: 20, 1: 15, 2: 10])
    }

    @Test("NoEntries decodes from an indexed delta dictionary")
    func noEntriesFromDictionary() throws {
        let data = try decode(#"{"NoEntries":{"0":20,"1":15,"2":10}}"#)

        #expect(data.noEntries == [0: 20, 1: 15, 2: 10])
    }

    @Test("merging a partial NoEntries delta updates only that part")
    func noEntriesPartialMerge() throws {
        var base = try decode(#"{"NoEntries":[20,15,10]}"#)
        let delta = try decode(#"{"NoEntries":{"1":16}}"#)

        base.merge(with: delta)

        #expect(base.noEntries == [0: 20, 1: 16, 2: 10])
    }

    @Test("TimingData without NoEntries leaves it nil")
    func noEntriesMissing() throws {
        let data = try decode(#"{"Lines":{}}"#)

        #expect(data.noEntries == nil)
    }
}
