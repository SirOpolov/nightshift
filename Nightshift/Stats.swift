import Foundation
import GlassCalendar

/// The "YYYY-MM-DD" keys of every day from `start` to `end`, both included. Empty when `end` is before `start`.
/// Days go by key, so the time of `start` and `end` never matters.
func dayKeys(from start: Date, to end: Date) -> [String] {
    let calendar = isoCalendar()
    let last = dayKey(end)
    var keys: [String] = []
    var day = start
    var key = dayKey(day)
    while key <= last {
        keys.append(key)
        guard let next = calendar.date(byAdding: .day, value: 1, to: day) else { break }
        day = next
        key = dayKey(day)
    }
    return keys
}

struct Stats {
    var minutes = 0
    var overtime = 0
    var vacationDays = 0
    var counts: [String: Int] = [:]

    init(entries: [String: String], overtime overtimeMinutes: [String: Int] = [:], shiftTypes: [ShiftType], from start: Date, to end: Date, today: Date) {
        let last = dayKey(today)
        for key in dayKeys(from: start, to: end) where key <= last {
            overtime += overtimeMinutes[key] ?? 0
            if let shift = shiftTypes.first(where: { $0.id == entries[key] }) {
                minutes += shift.minutes
                counts[shift.id, default: 0] += 1
                if shift.vacation {
                    vacationDays += 1
                }
            }
        }
    }
}
