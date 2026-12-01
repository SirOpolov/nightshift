import SwiftUI
import UniformTypeIdentifiers
import GlassUI
import GlassCalendar

/// Everything Nightshift stores: the shift of each day, the overtime of each day and the shift types.
struct Backup: Codable, Equatable {
    var format = "nightshift-backup"
    var version = 1
    var entries: [String: String]
    var overtime: [String: Int]
    var shiftTypes: [ShiftType]
}

/// The backup as JSON with sorted keys, so two backups of the same data are the same file.
func backupData(_ backup: Backup) throws -> Data {
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
    return try encoder.encode(backup)
}

/// The backup in a file. Throws for anything that is not a Nightshift backup. Days that are no real "YYYY-MM-DD"
/// day and overtime outside 1 minute to 23:59 hours are left out.
func readBackup(_ data: Data) throws -> Backup {
    guard var backup = try? JSONDecoder().decode(Backup.self, from: data), backup.format == "nightshift-backup" else {
        throw BackupError()
    }
    backup.entries = backup.entries.filter { parseDayKey($0.key) != nil }
    backup.overtime = backup.overtime.filter { parseDayKey($0.key) != nil && (1...1439).contains($0.value) }
    return backup
}

struct BackupError: LocalizedError {
    var errorDescription: String? {
        tr("This is not a Nightshift backup.")
    }
}

/// A backup handed to the share sheet as a JSON file named after the day it was made.
struct BackupFile: Transferable {
    let backup: Backup

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .json) { file in
            try backupData(file.backup)
        }
        .suggestedFileName { _ in "Nightshift Backup " + dayKey(.now) + ".json" }
    }
}
