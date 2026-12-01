import Foundation
import Observation
import GlassUI
import GlassCalendar

/// The decoded content of a JSON file, nil when there is no file. A file that cannot be read is first copied to
/// "<name>.damaged.json", so the next save cannot overwrite what is left of it.
func loadJSON<T: Decodable>(_ type: T.Type, from url: URL) -> T? {
    guard let data = try? Data(contentsOf: url) else { return nil }
    if let value = try? JSONDecoder().decode(type, from: data) {
        return value
    }
    let copy = url.deletingPathExtension().appendingPathExtension("damaged.json")
    try? FileManager.default.removeItem(at: copy)
    try? FileManager.default.copyItem(at: url, to: copy)
    return nil
}

@Observable
class Store {
    var entries: [String: String] = [:]
    private(set) var overtime: [String: Int] = [:]
    private(set) var shiftTypes: [ShiftType] = []
    var saveError: String?
    private let file = URL.documentsDirectory.appending(path: "entries.json")
    private let shiftFile = URL.documentsDirectory.appending(path: "schichten.json")
    private let overtimeFile = URL.documentsDirectory.appending(path: "overtime.json")
    private let colors = ["#F8C8DC", "#A8E6CF", "#FFCBA4", "#D7BDE2", "#B5D8F7", "#FFF3A3"]

    init() {
        entries = loadJSON([String: String].self, from: file) ?? [:]
        overtime = loadJSON([String: Int].self, from: overtimeFile) ?? [:]
        if let saved = loadJSON([ShiftType].self, from: shiftFile) {
            shiftTypes = saved
        } else {
            shiftTypes = startShifts(hasEntries: !entries.isEmpty)
            saveShifts()
        }
    }

    func shift(on date: Date) -> ShiftType? {
        let id = entries[dayKey(date)]
        return shiftTypes.first { $0.id == id }
    }

    func overtimeMinutes(on date: Date) -> Int {
        overtime[dayKey(date)] ?? 0
    }

    func set(_ shift: ShiftType?, from start: Date, to end: Date) {
        for key in dayKeys(from: start, to: end) {
            entries[key] = shift?.id
        }
        save()
    }

    func setOvertime(_ minutes: Int, on date: Date) {
        overtime[dayKey(date)] = minutes > 0 ? minutes : nil
        saveOvertime()
    }

    func stats(from start: Date, to end: Date) -> Stats {
        Stats(entries: entries, overtime: overtime, shiftTypes: shiftTypes, from: start, to: end, today: .now)
    }

    func add(id: String, name: String, start: String, end: String) {
        let color = colors[shiftTypes.count % colors.count]
        shiftTypes.append(ShiftType(id: id, name: name, start: start, end: end, color: color, vacation: false))
        saveShifts()
    }

    func remove(_ ids: Set<String>) {
        shiftTypes.removeAll { ids.contains($0.id) }
        entries = entries.filter { !ids.contains($0.value) }
        saveShifts()
        save()
    }

    var backup: Backup {
        Backup(entries: entries, overtime: overtime, shiftTypes: shiftTypes)
    }

    /// Replaces entries, overtime and shift types with those of `backup`.
    func restore(_ backup: Backup) {
        entries = backup.entries
        overtime = backup.overtime
        shiftTypes = backup.shiftTypes
        save()
        saveOvertime()
        saveShifts()
    }

    func clear() {
        entries = [:]
        overtime = [:]
        save()
        saveOvertime()
    }

    private func save() {
        write(entries, to: file)
    }

    private func saveOvertime() {
        write(overtime, to: overtimeFile)
    }

    private func saveShifts() {
        write(shiftTypes, to: shiftFile)
    }

    private func write<T: Encodable>(_ value: T, to url: URL) {
        do {
            try JSONEncoder().encode(value).write(to: url, options: .atomic)
        } catch {
            saveError = tr("Your changes could not be saved. \(error.localizedDescription)")
        }
    }
}
