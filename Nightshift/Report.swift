import SwiftUI
import GlassUI
import GlassCalendar
import GlassExport

struct YearReport {
    let year: Int
    let shifts: [ShiftType]
    let months: [Stats]
    let total: Stats

    init(store: Store, year: Int) {
        self.year = year
        shifts = store.shiftTypes
        months = (1...12).map { store.stats(from: date(year, $0, 1), to: date(year, $0, daysInMonth(year: year, month: $0))) }
        total = store.stats(from: date(year, 1, 1), to: date(year, 12, 31))
    }

    func workDays(_ stats: Stats) -> Int {
        shifts.filter { $0.start != nil }.reduce(0) { $0 + (stats.counts[$1.id] ?? 0) }
    }
}

/// The yearly report as a printable page in the app language: totals, then a table of the months and of the shifts.
struct YearReportPage: View {
    let report: YearReport

    var body: some View {
        ReportPage(title: tr("Report \(String(report.year))"), subtitle: "Nightshift", footer: tr("Created on \(today) · 30 minute break deducted per work day · Only days up to today")) {
            HStack(spacing: 30) {
                summary(tr("Hours"), hoursText(report.total.minutes))
                summary(tr("Work days"), String(report.workDays(report.total)))
                summary(tr("Vacation days"), String(report.total.vacationDays))
            }
            ReportTable(
                title: tr("Months"),
                header: [tr("Month"), tr("Work days"), tr("Vacation"), tr("Hours")],
                rows: (0..<12).map { index in
                    let stats = report.months[index]
                    return [monthName(index + 1), String(report.workDays(stats)), String(stats.vacationDays), hoursText(stats.minutes)]
                },
                total: [tr("Total"), String(report.workDays(report.total)), String(report.total.vacationDays), hoursText(report.total.minutes)]
            )
            ReportTable(
                title: tr("Shifts"),
                header: [tr("Shift"), tr("Time"), tr("Count"), tr("Hours")],
                rows: report.shifts.map { shift in
                    let count = report.total.counts[shift.id] ?? 0
                    return [shift.label, shift.time, String(count), hoursText(count * shift.minutes)]
                },
                total: [tr("Total"), "", String(report.total.counts.values.reduce(0, +)), hoursText(report.total.minutes)]
            )
        }
    }

    private func summary(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(verbatim: label)
                .font(.system(size: 9))
                .foregroundStyle(Color.gray)
            Text(verbatim: value)
                .font(.system(size: 18, weight: .semibold))
        }
    }
}

struct ReportTable: View {
    let title: String
    let header: [String]
    let rows: [[String]]
    let total: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(verbatim: title)
                .font(.system(size: 13, weight: .semibold))
            VStack(spacing: 0) {
                line(header)
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(Color.white)
                    .background(Color(red: 0.15, green: 0.25, blue: 0.45))
                ForEach(rows.indices, id: \.self) { index in
                    line(rows[index])
                        .font(.system(size: 10))
                        .background(index % 2 == 1 ? Color(white: 0.94) : Color.white)
                }
                line(total)
                    .font(.system(size: 10, weight: .bold))
                    .overlay(alignment: .top) {
                        Rectangle()
                            .fill(Color.black)
                            .frame(height: 1)
                    }
            }
            .overlay {
                Rectangle()
                    .strokeBorder(Color(white: 0.75), lineWidth: 0.5)
            }
        }
    }

    private func line(_ cells: [String]) -> some View {
        HStack(spacing: 0) {
            ForEach(cells.indices, id: \.self) { index in
                Text(verbatim: cells[index])
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: index == 0 ? .leading : .trailing)
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
    }
}

private var today: String {
    Date.now.formatted(Date.FormatStyle(date: .numeric, time: .omitted).locale(appLocale()))
}
