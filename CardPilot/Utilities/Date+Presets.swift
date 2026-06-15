import Foundation

extension Date {
    static func daysFromNow(_ days: Int, calendar: Calendar = .current) -> Date {
        calendar.date(byAdding: .day, value: days, to: .now) ?? .now
    }
}
