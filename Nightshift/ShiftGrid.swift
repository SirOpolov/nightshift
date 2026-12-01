import SwiftUI
import GlassCalendar

/// A month of shifts: each day in its shift colour with name, description, times and overtime. Tapping a day of the
/// calendar can open the overtime popover through `overtimeDay`.
struct ShiftGrid: View {
    @Environment(Store.self) private var store
    let year: Int
    let month: Int
    var compact = false
    var selected: Date?
    var overtimeDay: Binding<Date?> = .constant(nil)
    var tap: ((Date) -> Void)?

    var body: some View {
        MonthGrid(year: year, month: month, selected: selected, fill: { store.shift(on: $0)?.tint }, fillText: .black, onTap: tap) { day in
            ShiftCell(shift: store.shift(on: day), overtime: store.overtimeMinutes(on: day), compact: compact)
                .popover(isPresented: popover(day)) {
                    OvertimeForm(date: day)
                        .frame(minWidth: 300, minHeight: 260)
                        .presentationCompactAdaptation(.popover)
                }
        }
    }

    private func popover(_ day: Date) -> Binding<Bool> {
        Binding {
            overtimeDay.wrappedValue.map { isSameDay($0, day) } ?? false
        } set: { shown in
            if !shown {
                overtimeDay.wrappedValue = nil
            }
        }
    }
}

struct ShiftCell: View {
    let shift: ShiftType?
    let overtime: Int
    let compact: Bool

    var body: some View {
        VStack(spacing: 2) {
            if let shift {
                Text(shift.title)
                    .font(.caption.weight(.semibold))
                Text(shift.name)
                    .font(.caption2)
                if !compact {
                    Text(shift.cellTime)
                        .font(.system(size: 9))
                        .lineLimit(2)
                        .multilineTextAlignment(.center)
                }
            }
            if overtime > 0 {
                Text("+" + hoursText(overtime))
                    .font(.system(size: 9, weight: .bold))
            }
        }
        .frame(maxWidth: .infinity, minHeight: 1)
    }
}
