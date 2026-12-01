import SwiftUI
import GlassUI

/// The look of Nightshift: the turquoise accent people may swap for a swatch or a colour of their own, rounded font.
let brand = Brand(name: "Nightshift", accent: turquoiseAccent, accentPolicy: .selectable([turquoiseAccent] + accentSwatches), rounded: true)

@main
struct NightshiftApp: App {
    @State private var store = Store()

    init() {
        migrateTextSize(.standard)
    }

    var body: some Scene {
        WindowGroup {
            TabView {
                Tab("Calendar", systemImage: "calendar") {
                    CalendarView()
                }
                Tab("Statistics", systemImage: "chart.bar") {
                    StatsView()
                }
                Tab("Settings", systemImage: "gearshape") {
                    SettingsView()
                }
            }
            .environment(store)
            .toast($store.saveError)
            .glassApp(brand)
        }
    }
}
