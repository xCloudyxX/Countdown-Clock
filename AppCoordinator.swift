import Foundation
import AppKit
import Combine

final class AppCoordinator: ObservableObject {
    weak var timerManager: TimerManager?

    func configure(timerManager: TimerManager) {
        self.timerManager = timerManager
    }

    func showFloatingPanel() {
        guard let timerManager = timerManager else { return }
        FloatingPanelManager.shared.show(timerManager: timerManager)
    }

    func hideFloatingPanel() {
        FloatingPanelManager.shared.hide()
    }
}
