import Foundation

enum Filter: String, CaseIterable {
    case all = "All"
    case open = "Open"
    case done = "Done"
}

@MainActor
class ReminderStore: ObservableObject {
    @Published var reminders: [Reminder] = []
    @Published var filter: Filter = .all

    var filtered: [Reminder] {
        switch filter {
        case .all: return reminders
        case .open: return reminders.filter { !$0.done }
        case .done: return reminders.filter { $0.done }
        }
    }

    private var fileURL: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("reminders.json")
    }

    init() { load() }

    func add(title: String, note: String, date: Date?) {
        let r = Reminder(title: title, note: note, date: date)
        reminders.insert(r, at: 0)
        save()
    }

    func toggleDone(_ id: String) {
        guard let i = reminders.firstIndex(where: { $0.id == id }) else { return }
        reminders[i].done.toggle()
        save()
    }

    func delete(_ id: String) {
        reminders.removeAll { $0.id == id }
        save()
    }

    func update(id: String, title: String, note: String, date: Date?) {
        guard let i = reminders.firstIndex(where: { $0.id == id }) else { return }
        reminders[i].title = title
        reminders[i].note = note
        reminders[i].date = date
        save()
    }

    private func save() {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        try? encoder.encode(reminders).write(to: fileURL)
    }

    private func load() {
        guard let data = try? Data(contentsOf: fileURL) else { return }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        reminders = (try? decoder.decode([Reminder].self, from: data)) ?? []
    }
}
