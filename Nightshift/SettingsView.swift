import SwiftUI
import GlassUI
import GlassCalendar
import GlassExport

/// Moves the font size of Nightshift 1.2 (0 to 4, small to extra large) to the glass text size (1 to 5) once.
/// An existing text size stays. Without a font size the text size keeps following the iPhone.
func migrateTextSize(_ defaults: UserDefaults) {
    guard defaults.object(forKey: textSizeKey) == nil, defaults.object(forKey: "fontSize") != nil else { return }
    defaults.set(defaults.integer(forKey: "fontSize") + 1, forKey: textSizeKey)
}

struct SettingsView: View {
    @Environment(Store.self) private var store
    @State private var exportYear = isoCalendar().component(.year, from: .now)
    @State private var exporting = false

    var body: some View {
        NavigationStack {
            Form {
                AppearanceSection()
                LanguageSection()
                Section {
                    NavigationLink("Edit Shifts") {
                        ShiftEditor()
                    }
                    ForEach(store.shiftTypes) { shift in
                        HStack {
                            Circle()
                                .fill(shift.tint)
                                .frame(width: 12, height: 12)
                            Text(shift.label)
                            Spacer()
                            Text(shift.time)
                                .foregroundStyle(.secondary)
                        }
                    }
                } header: {
                    Text("Shifts")
                } footer: {
                    Text("A 30 minute break is deducted per work day. Vacation and Day off count 0 hours. Statistics only count days up to today.")
                }
                Section {
                    Picker("Year", selection: $exportYear) {
                        ForEach(years, id: \.self) { value in
                            Text(String(value)).tag(value)
                        }
                    }
                    Button("Export Report") {
                        exporting = true
                    }
                } header: {
                    Text("Export")
                } footer: {
                    Text("Yearly report as PDF or PNG to share, save or print.")
                }
                AboutSection()
                DangerSection(tr("Delete All Data"), message: tr("Every entry and all overtime will be deleted. Your shifts stay.")) {
                    store.clear()
                }
            }
            .navigationTitle("Settings")
            .sheet(isPresented: $exporting) {
                ExportSheet(name: tr("Nightshift Report \(String(exportYear))"), report: YearReportPage(report: YearReport(store: store, year: exportYear)))
            }
        }
    }

    private var years: [Int] {
        let used = store.entries.keys.compactMap { Int($0.prefix(4)) }
        return Set(used + [isoCalendar().component(.year, from: .now)]).sorted()
    }
}
