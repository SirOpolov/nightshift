import XCTest
@testable import Nightshift

final class StringsTests: XCTestCase {
    func testBothLanguagesHaveTheSameKeys() throws {
        func keys(_ language: String) throws -> Set<String> {
            let path = try XCTUnwrap(Bundle.main.path(forResource: "Localizable", ofType: "strings", inDirectory: nil, forLocalization: language))
            let table = try XCTUnwrap(NSDictionary(contentsOfFile: path) as? [String: String])
            return Set(table.keys)
        }
        XCTAssertEqual(try keys("en"), try keys("de"))
    }

    func testBrandSpeaksBothLanguages() {
        XCTAssertEqual(brand.languages, ["en", "de"])
    }

    func testOnlyVacationAndDayOffAreTranslated() {
        let stored = UserDefaults.standard.object(forKey: "language")
        defer { UserDefaults.standard.set(stored, forKey: "language") }
        let shift = { (id: String) in ShiftType(id: id, name: "", start: nil, end: nil, color: "#FFFFFF", vacation: false).title }
        UserDefaults.standard.set("en", forKey: "language")
        XCTAssertEqual(shift("Frei"), "Day off")
        XCTAssertEqual(shift("Urlaub"), "Vacation")
        XCTAssertEqual(shift("Add"), "Add")
        UserDefaults.standard.set("de", forKey: "language")
        XCTAssertEqual(shift("Frei"), "Frei")
        XCTAssertEqual(shift("Urlaub"), "Urlaub")
        XCTAssertEqual(shift("Hours"), "Hours")
    }
}
