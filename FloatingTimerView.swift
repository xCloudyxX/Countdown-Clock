import SwiftUI

struct FloatingTimerView: View {
    @EnvironmentObject private var timerManager: TimerManager

    var body: some View {
        VStack(spacing: 8) {
            if let timer = timerManager.activeTimer {
                Text(timer.title)
                    .font(.headline)
                    .lineLimit(1)

                Text(timerManager.remainingText(for: timer))
                    .font(.title3)
                    .monospacedDigit()

                if timer.isExpired {
                    Text("Expired")
                        .font(.caption)
                        .foregroundStyle(.red)
                }
            } else {
                Text("No Active Timer")
                    .font(.headline)
            }
        }
        .padding(16)
        .frame(width: 260, height: 120)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}
