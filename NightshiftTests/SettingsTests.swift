import XCTest
@testable import Nightshift

final class SettingsTests: XCTestCase {
    private func emptyDefaults() -> UserDefaults {
        let defaults = UserDefaults(suiteName: "SettingsTests")!
        defaults.removePersistentDomain(forName: "SettingsTests")
        return defaults
    }

    func testFontSizeMovesToTextSize() {
        for size in 0...4 {
            let defaults = emptyDefaults()
            defaults.set(size, forKey: "fontSize")
            migrateTextSize(defaults)
            XCTAssertEqual(defaults.integer(forKey: "textSize"), size + 1)
        }
    }

    func testExistingTextSizeStays() {
        let defaults = emptyDefaults()
        defaults.set(4, forKey: "fontSize")
        defaults.set(0, forKey: "textSize")
        migrateTextSize(defaults)
        XCTAssertEqual(defaults.integer(forKey: "textSize"), 0)
    }

    func testWithoutFontSizeTextSizeFollowsTheIPhone() {
        let defaults = emptyDefaults()
        migrateTextSize(defaults)
        XCTAssertNil(defaults.object(forKey: "textSize"))
        XCTAssertEqual(defaults.integer(forKey: "textSize"), 0)
    }
}
