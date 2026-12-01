import XCTest
@testable import Nightshift

final class FormTests: XCTestCase {
    func testOvertimeErrors() {
        XCTAssertEqual(overtimeErrors(hours: "", minutes: ""), [])
        XCTAssertEqual(overtimeErrors(hours: "23", minutes: "59"), [])
        XCTAssertEqual(overtimeErrors(hours: "24", minutes: "0").count, 1)
        XCTAssertEqual(overtimeErrors(hours: "1", minutes: "60").count, 1)
    }

    func testShiftErrors() {
        let existing = [ShiftType(id: "F15", name: "früh", start: "06:45", end: "14:57", color: "#F8C8DC", vacation: false)]
        XCTAssertEqual(shiftErrors(id: "S21", existing: existing), [])
        XCTAssertEqual(shiftErrors(id: "", existing: existing).count, 1)
        XCTAssertEqual(shiftErrors(id: "  ", existing: existing).count, 1)
        XCTAssertEqual(shiftErrors(id: "F15", existing: existing).count, 1)
    }
}
