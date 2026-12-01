import XCTest
@testable import Nightshift

final class BackupTests: XCTestCase {
    let backup = Backup(entries: ["2026-11-09": "F15", "2026-11-10": "Urlaub"], overtime: ["2026-11-09": 90], shiftTypes: startShifts(hasEntries: true))

    func testRoundTrip() throws {
        XCTAssertEqual(try readBackup(backupData(backup)), backup)
    }

    func testOtherFilesAreRejected() {
        XCTAssertThrowsError(try readBackup(Data("{}".utf8)))
        XCTAssertThrowsError(try readBackup(Data("[1, 2]".utf8)))
        XCTAssertThrowsError(try readBackup(Data(#"{"format":"other","version":1,"entries":{},"overtime":{},"shiftTypes":[]}"#.utf8)))
    }

    func testBrokenDaysAndOvertimeAreLeftOut() throws {
        var broken = backup
        broken.entries["2026-02-30"] = "F15"
        broken.entries["yesterday"] = "F15"
        broken.overtime["2026-11-10"] = 1440
        broken.overtime["2026-11-11"] = 0
        broken.overtime["2026-13-01"] = 30
        XCTAssertEqual(try readBackup(backupData(broken)), backup)
    }
}
