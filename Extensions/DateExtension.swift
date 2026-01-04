import Foundation

extension Date {
    func startOfDay(hour: Int = 0) -> Date {
        let calendar = Calendar.current
        var components = calendar.dateComponents([.year, .month, .day], from: self)
        components.hour = hour
        components.minute = 0
        components.second = 0
        return calendar.date(from: components) ?? self
    }
}
