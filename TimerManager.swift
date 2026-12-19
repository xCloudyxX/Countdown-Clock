import Foundation
import Combine

final class TimerManager: ObservableObject {
    @Published var timers: [CountdownItem] = []
    @Published var selectedTimerID: UUID?
    @Published var now: Date = Date()

    private var timer: Timer?

    init() {
        loadTimers()
        startClock()

        if selectedTimerID == nil {
            selectedTimerID = timers.first?.id
        }
    }

    deinit {
        timer?.invalidate()
    }

    private func startClock() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            self?.now = Date()
        }

        if let timer = timer {
            RunLoop.main.add(timer, forMode: .common)
        }
    }

    var selectedTimer: CountdownItem? {
        guard let selectedTimerID else { return nil }
        return timers.first(where: { $0.id == selectedTimerID })
    }

    var activeTimer: CountdownItem? {
        timers.first(where: { $0.isActive }) ?? selectedTimer
    }

    var menuBarTitle: String {
        guard let timer = activeTimer else { return "No Timer" }
        return shortRemainingText(for: timer)
    }

    func addTimer(title: String, targetDate: Date) {
        let shouldActivate = timers.isEmpty
        let newTimer = CountdownItem(title: title, targetDate: targetDate, isActive: shouldActivate)

        if shouldActivate {
            timers = timers.map {
                var copy = $0
                copy.isActive = false
                return copy
            }
        }

        timers.append(newTimer)
        selectedTimerID = newTimer.id
        saveTimers()
    }

    func deleteTimer(_ timer: CountdownItem) {
        timers.removeAll { $0.id == timer.id }

        if selectedTimerID == timer.id {
            selectedTimerID = timers.first?.id
        }

        if !timers.contains(where: { $0.isActive }), let firstID = timers.first?.id {
            activateTimer(with: firstID)
        } else {
            saveTimers()
        }
    }

    func activateTimer(with id: UUID) {
        timers = timers.map { item in
            var copy = item
            copy.isActive = (item.id == id)
            return copy
        }
        selectedTimerID = id
        saveTimers()
    }

    func updateSelectedTimer(title: String, targetDate: Date) {
        guard let selectedTimerID,
              let index = timers.firstIndex(where: { $0.id == selectedTimerID }) else { return }

        timers[index].title = title
        timers[index].targetDate = targetDate
        saveTimers()
    }

    func selectTimer(with id: UUID) {
        selectedTimerID = id
    }

    func remainingText(for item: CountdownItem) -> String {
        let totalSeconds = max(0, Int(item.targetDate.timeIntervalSince(now)))
        let days = totalSeconds / 86400
        let hours = (totalSeconds % 86400) / 3600
        let minutes = (totalSeconds % 3600) / 60
        let seconds = totalSeconds % 60

        return "\(days)d \(hours)h \(minutes)m \(seconds)s"
    }

    func shortRemainingText(for item: CountdownItem) -> String {
        let totalSeconds = max(0, Int(item.targetDate.timeIntervalSince(now)))
        let days = totalSeconds / 86400
        let hours = (totalSeconds % 86400) / 3600
        return "\(days)d \(hours)h"
    }

    private func saveTimers() {
        do {
            let data = try JSONEncoder().encode(timers)
            UserDefaults.standard.set(data, forKey: "saved_countdown_timers")
            UserDefaults.standard.set(selectedTimerID?.uuidString, forKey: "selected_timer_id")
        } catch {
            print("Failed to save timers: \(error)")
        }
    }

    private func loadTimers() {
        if let data = UserDefaults.standard.data(forKey: "saved_countdown_timers") {
            do {
                timers = try JSONDecoder().decode([CountdownItem].self, from: data)
            } catch {
                print("Failed to load timers: \(error)")
            }
        }

        if let selectedIDString = UserDefaults.standard.string(forKey: "selected_timer_id"),
           let uuid = UUID(uuidString: selectedIDString) {
            selectedTimerID = uuid
        }
    }
}
