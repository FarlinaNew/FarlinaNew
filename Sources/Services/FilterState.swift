import Foundation

enum QuickRange: String, CaseIterable, Identifiable {
    case thisYear = "This Year"
    case lastYear = "Last Year"
    case last30Days = "Last 30 Days"
    case allTime = "All Time"
    case custom = "Custom"
    var id: String { rawValue }
}

final class FilterState: ObservableObject {
    @Published var selectedRange: QuickRange = .allTime
    @Published var customStart: Date = Calendar.current.date(byAdding: .month, value: -1, to: Date()) ?? Date()
    @Published var customEnd: Date = Date()

    var activeInterval: DateInterval? {
        switch selectedRange {
        case .allTime: return nil
        case .thisYear:
            let year = Calendar.current.component(.year, from: Date())
            let start = Calendar.current.date(from: DateComponents(year: year, month: 1, day: 1))!
            let end = Calendar.current.date(from: DateComponents(year: year, month: 12, day: 31, hour: 23, minute: 59, second: 59))!
            return DateInterval(start: start, end: end)
        case .lastYear:
            let year = Calendar.current.component(.year, from: Date()) - 1
            let start = Calendar.current.date(from: DateComponents(year: year, month: 1, day: 1))!
            let end = Calendar.current.date(from: DateComponents(year: year, month: 12, day: 31, hour: 23, minute: 59, second: 59))!
            return DateInterval(start: start, end: end)
        case .last30Days:
            let end = Date()
            let start = Calendar.current.date(byAdding: .day, value: -30, to: end)!
            return DateInterval(start: start, end: end)
        case .custom:
            return DateInterval(start: customStart, end: customEnd)
        }
    }

    func contains(_ date: Date) -> Bool {
        guard let interval = activeInterval else { return true }
        return interval.contains(date)
    }
}
