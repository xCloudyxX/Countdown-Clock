import SwiftUI
import AppKit

struct MenuBarTimerView: View {
    @EnvironmentObject private var timerManager: TimerManager
    @EnvironmentObject private var appCoordinator: AppCoordinator

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let timer = timerManager.activeTimer {
                Text(timer.title)
                    .font(.headline)

                Text(timerManager.remainingText(for: timer))
                    .monospacedDigit()

                Button("Show Floating Timer") {
                    appCoordinator.showFloatingPanel()
                }

                Divider()

                Text("Switch Active Timer")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                ForEach(timerManager.timers) { item in
                    Button(item.title) {
                        timerManager.activateTimer(with: item.id)
                    }
                }
            } else {
                Text("No timers")
                    .font(.headline)
            }

            Divider()

            Button("Quit") {
                NSApplication.shared.terminate(nil)
            }
        }
        .padding()
        .frame(width: 260)
    }
}
