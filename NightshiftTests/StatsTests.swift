import XCTest
@testable import Nightshift

final class StatsTests: XCTestCase {
    let early = ShiftType(id: "F15", name: "früh", start: "06:45", end: "14:57", color: "#F8C8DC", vacation: false)
    let night = ShiftType(id: "N", name: "nacht", start: "21:00", end: "07:00", color: "#FFCBA4", vacation: false)
    let vacation = ShiftType(id: "Urlaub", name: "", start: nil, end: nil, color: "#FFF3A3", vacation: true)

    private func day(_ year: Int, _ month: Int, _ day: Int, hour: Int = 12) -> Date {
        Calendar(identifier: .iso8601).date(from: DateComponents(year: year, month: month, day: day, hour: hour))!
    }

    func testNetMinutes() {
        XCTAssertEqual(early.minutes, 462)
        XCTAssertEqual(night.minutes, 570)
        XCTAssertEqual(vacation.minutes, 0)
    }

    func testStatsCountOnlyUntilToday() {
        let entries = ["2026-11-09": "F15", "2026-11-10": "N", "2026-11-11": "Urlaub", "2026-11-20": "F15"]
        let stats = Stats(entries: entries, shiftTypes: [early, night, vacation], from: day(2026, 11, 1), to: day(2026, 11, 30), today: day(2026, 11, 13))
        XCTAssertEqual(stats.minutes, 1032)
        XCTAssertEqual(stats.vacationDays, 1)
        XCTAssertEqual(stats.counts, ["F15": 1, "N": 1, "Urlaub": 1])
    }

    func testOvertimeCountsOnlyUntilToday() {
        let overtime = ["2026-10-31": 60, "2026-11-09": 90, "2026-11-12": 15, "2026-11-20": 120]
        let stats = Stats(entries: [:], overtime: overtime, shiftTypes: [], from: day(2026, 11, 1), to: day(2026, 11, 30), today: day(2026, 11, 13))
        XCTAssertEqual(stats.overtime, 105)
    }

    func testTodayCountsFromItsFirstHour() {
        let stats = Stats(entries: ["2026-11-13": "F15"], overtime: ["2026-11-13": 30], shiftTypes: [early], from: day(2026, 11, 1), to: day(2026, 11, 30), today: day(2026, 11, 13, hour: 0))
        XCTAssertEqual(stats.minutes, 462)
        XCTAssertEqual(stats.overtime, 30)
    }

    func testTomorrowDoesNotCount() {
        let stats = Stats(entries: ["2026-11-14": "F15"], overtime: ["2026-11-14": 30], shiftTypes: [early], from: day(2026, 11, 1), to: day(2026, 11, 30), today: day(2026, 11, 13, hour: 23))
        XCTAssertEqual(stats.minutes, 0)
        XCTAssertEqual(stats.overtime, 0)
    }

    func testDayKeysAcrossMonthEnd() {
        XCTAssertEqual(dayKeys(from: day(2026, 1, 30, hour: 23), to: day(2026, 2, 2, hour: 0)), ["2026-01-30", "2026-01-31", "2026-02-01", "2026-02-02"])
        XCTAssertEqual(dayKeys(from: day(2028, 2, 28), to: day(2028, 3, 1)), ["2028-02-28", "2028-02-29", "2028-03-01"])
        XCTAssertEqual(dayKeys(from: day(2026, 11, 13), to: day(2026, 11, 13)), ["2026-11-13"])
        XCTAssertEqual(dayKeys(from: day(2026, 11, 14), to: day(2026, 11, 13)), [])
    }

    func testStartShiftsKeepLegacyForExistingEntries() {
        XCTAssertEqual(startShifts(hasEntries: false).map(\.id), ["Urlaub", "Frei"])
        XCTAssertEqual(startShifts(hasEntries: true).map(\.id), ["F15", "S21", "N", "T07", "Urlaub", "Frei"])
        XCTAssertEqual(startShifts(hasEntries: true)[0].minutes, early.minutes)
    }
}
