import SwiftUI
import UniformTypeIdentifiers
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
    @State private var importing = false
    @State private var restoring: Backup?
    @State private var message: String?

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
                Section {
                    ShareLink(item: BackupFile(backup: store.backup), preview: SharePreview(tr("Nightshift Backup"))) {
                        Label("Save Backup", systemImage: "square.and.arrow.up")
                    }
                    Button("Restore Backup", systemImage: "square.and.arrow.down") {
                        importing = true
                    }
                    .confirmationDialog("Restore this backup?", isPresented: Binding(get: { restoring != nil }, set: { if !$0 { restoring = nil } }), titleVisibility: .visible) {
                        Button("Restore", role: .destructive) {
                            if let restoring {
                                store.restore(restoring)
                                message = tr("Backup restored.")
                            }
                        }
                    } message: {
                        Text("All entries, overtime and shifts in the app are replaced by the backup.")
                    }
                } header: {
                    Text("Backup")
                } footer: {
                    Text("Save a backup to Files or send it to yourself. Restoring replaces all entries, overtime and shifts.")
                }
                AboutSection()
                DangerSection(tr("Delete All Data"), message: tr("Every entry and all overtime will be deleted. Your shifts stay.")) {
                    store.clear()
                }
            }
            .navigationTitle("Settings")
            .fileImporter(isPresented: $importing, allowedContentTypes: [.json]) { result in
                open(result)
            }
            .toast($message)
            .sheet(isPresented: $exporting) {
                ExportSheet(name: tr("Nightshift Report \(String(exportYear))"), report: YearReportPage(report: YearReport(store: store, year: exportYear)))
            }
        }
    }

    private func open(_ result: Result<URL, Error>) {
        do {
            let url = try result.get()
            let access = url.startAccessingSecurityScopedResource()
            defer {
                if access {
                    url.stopAccessingSecurityScopedResource()
                }
            }
            restoring = try readBackup(Data(contentsOf: url))
        } catch {
            message = error.localizedDescription
        }
    }

    private var years: [Int] {
        let used = store.entries.keys.compactMap { Int($0.prefix(4)) }
        return Set(used + [isoCalendar().component(.year, from: .now)]).sorted()
    }
}
