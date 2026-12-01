import SwiftUI
import GlassUI

/// The errors of an overtime entry, which is at most 23 hours and 59 minutes. Empty fields count as 0.
func overtimeErrors(hours: String, minutes: String) -> [String] {
    (Int(hours) ?? 0) <= 23 && (Int(minutes) ?? 0) <= 59 ? [] : [tr("At most 23 hours and 59 minutes.")]
}

struct OvertimeForm: View {
    @Environment(Store.self) private var store
    let date: Date
    @State private var hours = ""
    @State private var minutes = ""
    @State private var hoursSelection: TextSelection?
    @State private var minutesSelection: TextSelection?

    private var total: Int {
        (Int(hours) ?? 0) * 60 + (Int(minutes) ?? 0)
    }

    var body: some View {
        let errors = overtimeErrors(hours: hours, minutes: minutes)
        FormSheet(LocalizedStringKey(tr("Overtime \(date.formatted(.dateTime.day().month(.twoDigits).locale(appLocale())))")), isDirty: total != store.overtimeMinutes(on: date), errors: errors) {
            store.setOvertime(total, on: date)
        } content: {
            Section {
                field("Hours", $hours, $hoursSelection)
                field("Minutes", $minutes, $minutesSelection)
            } footer: {
                ErrorText(errors)
            }
        }
        .onAppear {
            let total = store.overtimeMinutes(on: date)
            if total > 0 {
                hours = String(total / 60)
                minutes = String(total % 60)
            }
        }
    }

    private func field(_ label: LocalizedStringKey, _ text: Binding<String>, _ selection: Binding<TextSelection?>) -> some View {
        LabeledContent(label) {
            TextField("0", text: text, selection: selection)
                .keyboardType(.numberPad)
                .multilineTextAlignment(.trailing)
                .monospacedDigit()
                .onChange(of: text.wrappedValue) {
                    let digits = String(text.wrappedValue.filter { ("0"..."9").contains($0) }.prefix(2))
                    if digits != text.wrappedValue {
                        text.wrappedValue = digits
                    }
                }
                .onChange(of: selection.wrappedValue) {
                    let end = TextSelection(insertionPoint: text.wrappedValue.endIndex)
                    if selection.wrappedValue != end {
                        selection.wrappedValue = end
                    }
                }
        }
    }
}
