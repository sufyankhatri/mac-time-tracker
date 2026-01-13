import SwiftUI

@main
struct TimeTrackerApp: App {
    @StateObject private var timerManager = TimerManager()

    var body: some Scene {
        MenuBarExtra {
            ContentView(timerManager: timerManager)
        } label: {
            HStack(spacing: 4) {
                Image(systemName: timerManager.isRunning ? "timer" : "timer.circle")
                Text(timerManager.formattedTime)
                    .monospacedDigit()
            }
        }
        .menuBarExtraStyle(.window)
    }
}

struct TimeSession: Codable, Identifiable {
    let id: UUID
    let startTime: Date
    var endTime: Date?
    var duration: Int

    var formattedDuration: String {
        let hours = duration / 3600
        let minutes = (duration % 3600) / 60
        let seconds = duration % 60
        return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
    }

    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        return formatter.string(from: startTime)
    }
}

class TimerManager: ObservableObject {
    @Published var currentSessionSeconds: Int = 0
    @Published var isRunning = false
    @Published var sessions: [TimeSession] = []

    private var timer: Timer?
    private var currentSession: TimeSession?

    init() {
        loadSessions()
    }

    var formattedTime: String {
        let hours = currentSessionSeconds / 3600
        let minutes = (currentSessionSeconds % 3600) / 60
        let seconds = currentSessionSeconds % 60
        return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
    }

    var totalTrackedSeconds: Int {
        sessions.reduce(0) { $0 + $1.duration }
    }

    var formattedTotalTime: String {
        let hours = totalTrackedSeconds / 3600
        let minutes = (totalTrackedSeconds % 3600) / 60
        let seconds = totalTrackedSeconds % 60
        return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
    }

    func toggle() {
        if isRunning {
            stop()
        } else {
            start()
        }
    }

    func start() {
        isRunning = true
        currentSessionSeconds = 0
        currentSession = TimeSession(id: UUID(), startTime: Date(), endTime: nil, duration: 0)

        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            DispatchQueue.main.async {
                self?.currentSessionSeconds += 1
            }
        }
        RunLoop.main.add(timer!, forMode: .common)
    }

    func stop() {
        isRunning = false
        timer?.invalidate()
        timer = nil

        if var session = currentSession, currentSessionSeconds > 0 {
            session.endTime = Date()
            session.duration = currentSessionSeconds
            sessions.insert(session, at: 0)
            saveSessions()
        }
        currentSession = nil
        currentSessionSeconds = 0
    }

    func clearHistory() {
        sessions.removeAll()
        saveSessions()
    }

    private func saveSessions() {
        if let encoded = try? JSONEncoder().encode(sessions) {
            UserDefaults.standard.set(encoded, forKey: "timeSessions")
        }
    }

    private func loadSessions() {
        if let data = UserDefaults.standard.data(forKey: "timeSessions"),
           let decoded = try? JSONDecoder().decode([TimeSession].self, from: data) {
            sessions = decoded
        }
    }
}
