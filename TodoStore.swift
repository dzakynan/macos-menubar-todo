import Foundation
import SwiftUI
import Combine

struct TodoItem: Identifiable, Codable {
    var id = UUID()
    var title: String
    var isChecked: Bool = false
    var createdAt: Date = Date()
}

struct AppSettings: Codable {
    var autoResetEnabled: Bool = true
}

class TodoStore: ObservableObject {
    @Published var items: [TodoItem] = []
    @Published var settings: AppSettings = AppSettings()
    @Published var appTitle: String = "My Tasks"

    private let itemsKey = "todo_items"
    private let settingsKey = "todo_settings"
    private let lastResetKey = "last_reset_date"
    private let titleKey = "app_title"
    private var timer: Timer?

    init() {
        load()
        checkMidnightReset()
        scheduleMidnightTimer()
    }

    var remaining: Int {
        items.filter { !$0.isChecked }.count
    }

    func add(title: String) {
        guard !title.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        items.append(TodoItem(title: title))
        save()
    }

    func delete(at offsets: IndexSet) {
        items.remove(atOffsets: offsets)
        save()
    }

    func delete(item: TodoItem) {
        items.removeAll { $0.id == item.id }
        save()
    }

    func move(from source: IndexSet, to destination: Int) {
        items.move(fromOffsets: source, toOffset: destination)
        save()
    }

    func toggle(_ item: TodoItem) {
        if let i = items.firstIndex(where: { $0.id == item.id }) {
            items[i].isChecked.toggle()
            save()
        }
    }

    func updateTitle(_ item: TodoItem, newTitle: String) {
        if let i = items.firstIndex(where: { $0.id == item.id }) {
            items[i].title = newTitle
            save()
        }
    }

    func moveUp(index: Int) {
        guard index > 0 else { return }
        items.swapAt(index, index - 1)
        save()
    }

    func moveDown(index: Int) {
        guard index < items.count - 1 else { return }
        items.swapAt(index, index + 1)
        save()
    }

    func resetChecks() {

        for i in items.indices {
            items[i].isChecked = false
        }
        UserDefaults.standard.set(todayString(), forKey: lastResetKey)
        save()
    }

    private func checkMidnightReset() {
        guard settings.autoResetEnabled else { return }
        let lastReset = UserDefaults.standard.string(forKey: lastResetKey) ?? ""
        if lastReset != todayString() {
            resetChecks()
        }
    }

    private func scheduleMidnightTimer() {
        let now = Date()
        let calendar = Calendar.current
        guard let midnight = calendar.nextDate(
            after: now,
            matching: DateComponents(hour: 0, minute: 0, second: 0),
            matchingPolicy: .nextTime
        ) else { return }

        let interval = midnight.timeIntervalSince(now)
        timer = Timer.scheduledTimer(withTimeInterval: interval, repeats: false) { [weak self] _ in
            self?.checkMidnightReset()
            self?.timer = Timer.scheduledTimer(withTimeInterval: 86400, repeats: true) { [weak self] _ in
                self?.checkMidnightReset()
            }
        }
    }

    private func todayString() -> String {
        let fmt = DateFormatter()
        fmt.dateFormat = "yyyy-MM-dd"
        return fmt.string(from: Date())
    }

    func save() {
        if let data = try? JSONEncoder().encode(items) {
            UserDefaults.standard.set(data, forKey: itemsKey)
        }
        if let data = try? JSONEncoder().encode(settings) {
            UserDefaults.standard.set(data, forKey: settingsKey)
        }
        UserDefaults.standard.set(appTitle, forKey: titleKey)
    }

    func load() {
        if let data = UserDefaults.standard.data(forKey: itemsKey),
           let decoded = try? JSONDecoder().decode([TodoItem].self, from: data) {
            items = decoded
        }
        if let data = UserDefaults.standard.data(forKey: settingsKey),
           let decoded = try? JSONDecoder().decode(AppSettings.self, from: data) {
            settings = decoded
        }
        appTitle = UserDefaults.standard.string(forKey: titleKey) ?? "My Tasks"
    }
}
