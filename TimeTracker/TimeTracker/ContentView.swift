import SwiftUI

struct ContentView: View {
    @ObservedObject var timerManager: TimerManager
    @State private var showingTimesheet = false

    var body: some View {
        VStack(spacing: 16) {
            if showingTimesheet {
                TimesheetView(timerManager: timerManager, showingTimesheet: $showingTimesheet)
            } else {
                TimerView(timerManager: timerManager, showingTimesheet: $showingTimesheet)
            }
        }
        .frame(width: 300)
    }
}

struct TimerView: View {
    @ObservedObject var timerManager: TimerManager
    @Binding var showingTimesheet: Bool

    var body: some View {
        VStack(spacing: 20) {
            Text("Time Tracker")
                .font(.headline)
                .foregroundColor(.secondary)

            Text(timerManager.formattedTime)
                .font(.system(size: 48, weight: .medium, design: .monospaced))

            HStack(spacing: 12) {
                Button(action: { timerManager.toggle() }) {
                    HStack {
                        Image(systemName: timerManager.isRunning ? "stop.fill" : "play.fill")
                        Text(timerManager.isRunning ? "Stop" : "Start")
                    }
                    .frame(width: 80)
                }
                .buttonStyle(.borderedProminent)
                .tint(timerManager.isRunning ? .red : .green)
            }

            Divider()

            HStack {
                Text("Total Tracked:")
                    .foregroundColor(.secondary)
                Spacer()
                Text(timerManager.formattedTotalTime)
                    .font(.system(.body, design: .monospaced))
                    .fontWeight(.medium)
            }

            Button(action: { showingTimesheet = true }) {
                HStack {
                    Image(systemName: "list.bullet.rectangle")
                    Text("View Timesheet")
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)

            Button("Quit") {
                NSApplication.shared.terminate(nil)
            }
            .buttonStyle(.plain)
            .foregroundColor(.secondary)
            .font(.caption)
        }
        .padding(24)
    }
}

struct TimesheetView: View {
    @ObservedObject var timerManager: TimerManager
    @Binding var showingTimesheet: Bool

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Button(action: { showingTimesheet = false }) {
                    Image(systemName: "chevron.left")
                    Text("Back")
                }
                .buttonStyle(.plain)

                Spacer()

                Text("Timesheet")
                    .font(.headline)

                Spacer()

                Button(action: { timerManager.clearHistory() }) {
                    Text("Clear")
                        .foregroundColor(.red)
                }
                .buttonStyle(.plain)
            }

            Divider()

            HStack {
                Text("Total Time:")
                    .font(.headline)
                Spacer()
                Text(timerManager.formattedTotalTime)
                    .font(.system(.title2, design: .monospaced))
                    .fontWeight(.bold)
            }
            .padding(.vertical, 8)

            Divider()

            if timerManager.sessions.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "clock.badge.questionmark")
                        .font(.largeTitle)
                        .foregroundColor(.secondary)
                    Text("No sessions yet")
                        .foregroundColor(.secondary)
                    Text("Start tracking to see your history")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .frame(height: 150)
            } else {
                ScrollView {
                    LazyVStack(spacing: 8) {
                        ForEach(timerManager.sessions) { session in
                            SessionRow(session: session)
                        }
                    }
                }
                .frame(height: 200)
            }
        }
        .padding(20)
    }
}

struct SessionRow: View {
    let session: TimeSession

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(session.formattedDate)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            Text(session.formattedDuration)
                .font(.system(.body, design: .monospaced))
                .fontWeight(.medium)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color.secondary.opacity(0.1))
        .cornerRadius(8)
    }
}
