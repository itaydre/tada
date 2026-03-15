import Foundation

struct Reminder: Identifiable, Codable, Equatable {
    var id: String
    var title: String
    var note: String
    var date: Date?
    var done: Bool

    init(title: String, note: String = "", date: Date? = nil) {
        self.id = "\(Int(Date().timeIntervalSince1970))_\(UUID().uuidString.prefix(6))"
        self.title = title
        self.note = note
        self.date = date
        self.done = false
    }

    enum DateLabel {
        case today, overdue, future(String), none
    }

    var dateLabel: DateLabel {
        guard let date else { return .none }
        let cal = Calendar.current
        if cal.isDateInToday(date) { return .today }
        if date < cal.startOfDay(for: Date()) { return .overdue }
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        return .future(formatter.string(from: date))
    }
}
