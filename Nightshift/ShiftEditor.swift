import SwiftUI
import GlassUI
import GlassCalendar

struct ShiftEditor: View {
    @Environment(Store.self) private var store
    @State private var selected: Set<String> = []
    @State private var adding = false
    @State private var confirmDelete = false

    var body: some View {
        List(store.shiftTypes) { shift in
            Button {
                if selected.contains(shift.id) {
                    selected.remove(shift.id)
                } else {
                    selected.insert(shift.id)
                }
            } label: {
                HStack {
                    Circle()
                        .fill(shift.tint)
                        .frame(width: 12, height: 12)
                    Text(shift.label)
                    Spacer()
                    Text(shift.time)
                        .foregroundStyle(.secondary)
                    Image(systemName: selected.contains(shift.id) ? "checkmark.circle.fill" : "circle")
                        .foregroundStyle(.tint)
                }
            }
            .foregroundStyle(.primary)
        }
        .navigationTitle("Edit Shifts")
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            HStack(spacing: 12) {
                Button("Add") {
                    adding = true
                }
                .buttonStyle(.glassProminent)
                .popover(isPresented: $adding) {
                    ShiftForm()
                        .frame(minWidth: 320, minHeight: 360)
                        .presentationCompactAdaptation(.popover)
                }
                Button("Delete", role: .destructive) {
                    confirmDelete = true
                }
                .buttonStyle(.glass)
                .disabled(selected.isEmpty)
                .confirmationDialog(
                    selected.count == 1 ? tr("Delete shift?") : tr("Delete \(selected.count) shifts?"),
                    isPresented: $confirmDelete,
                    titleVisibility: .visible
                ) {
                    Button("Delete", role: .destructive) {
                        store.remove(selected)
                        selected = []
                    }
                }
            }
            .padding(.vertical, 8)
        }
    }
}

struct ShiftForm: View {
    @Environment(Store.self) private var store
    @State private var id = ""
    @State private var name = ""
    @State private var start = isoCalendar().date(bySettingHour: 6, minute: 0, second: 0, of: .now)!
    @State private var end = isoCalendar().date(bySettingHour: 14, minute: 0, second: 0, of: .now)!

    var body: some View {
        let errors = shiftErrors(id: id, existing: store.shiftTypes)
        FormSheet("New Shift", isDirty: !id.isEmpty || !name.isEmpty || time(start) != "06:00" || time(end) != "14:00", errors: errors, saveTitle: tr("Add")) {
            store.add(id: id, name: name, start: time(start), end: time(end))
        } content: {
            Section {
                TextField("Shift name (e.g. F15)", text: $id)
                TextField("Shift description (e.g. early)", text: $name)
                DatePicker("Start", selection: $start, displayedComponents: .hourAndMinute)
                DatePicker("End", selection: $end, displayedComponents: .hourAndMinute)
            } footer: {
                ErrorText(id.isEmpty ? [] : errors)
            }
        }
    }

    private func time(_ date: Date) -> String {
        let parts = isoCalendar().dateComponents([.hour, .minute], from: date)
        return String(format: "%02d:%02d", parts.hour ?? 0, parts.minute ?? 0)
    }
}

/// The errors of a new shift: it needs a name, and no other shift may have it.
func shiftErrors(id: String, existing: [ShiftType]) -> [String] {
    var errors: [String] = []
    if isBlank(id) {
        errors.append(tr("Enter a shift name."))
    }
    if existing.contains(where: { $0.id == id }) {
        errors.append(tr("This shift name already exists."))
    }
    return errors
}
