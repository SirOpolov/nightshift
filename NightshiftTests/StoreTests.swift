import XCTest
@testable import Nightshift
import GlassStorage

final class StoreTests: XCTestCase {
    private var folder: URL!

    override func setUpWithError() throws {
        folder = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    }

    override func tearDownWithError() throws {
        try FileManager.default.removeItem(at: folder)
    }

    func testReadsAFile() throws {
        let url = folder.appending(path: "entries.json")
        try Data(#"{"2026-11-09":"F15"}"#.utf8).write(to: url)
        XCTAssertEqual(loadJSONFile([String: String].self, from: url), ["2026-11-09": "F15"])
        XCTAssertFalse(FileManager.default.fileExists(atPath: folder.appending(path: "entries.damaged.json").path))
    }

    func testMissingFileIsNil() {
        XCTAssertNil(loadJSONFile([String: String].self, from: folder.appending(path: "entries.json")))
    }

    func testDamagedFileIsKeptAside() throws {
        let url = folder.appending(path: "entries.json")
        let damaged = Data(#"{"2026-11-09":"F1"#.utf8)
        try damaged.write(to: url)
        XCTAssertNil(loadJSONFile([String: String].self, from: url))
        XCTAssertEqual(try Data(contentsOf: folder.appending(path: "entries.damaged.json")), damaged)
    }
}
