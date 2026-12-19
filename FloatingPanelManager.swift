import SwiftUI
import AppKit
import Combine

final class FloatingPanelManager: ObservableObject {
    static let shared = FloatingPanelManager()

    private var panel: NSPanel?

    private init() {}

    func show(timerManager: TimerManager) {
        if let panel = panel {
            panel.makeKeyAndOrderFront(nil)
            panel.orderFrontRegardless()
            return
        }

        let contentView = FloatingTimerView()
            .environmentObject(timerManager)

        let hostingController = NSHostingController(rootView: contentView)

        let newPanel = NSPanel(
            contentRect: NSRect(x: 200, y: 200, width: 220, height: 110),
            styleMask: [.nonactivatingPanel, .titled, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )

        newPanel.isFloatingPanel = true
        newPanel.level = .floating
        newPanel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        newPanel.titleVisibility = .hidden
        newPanel.titlebarAppearsTransparent = true
        newPanel.isOpaque = false
        newPanel.backgroundColor = .clear
        newPanel.hasShadow = true
        newPanel.standardWindowButton(.closeButton)?.isHidden = true
        newPanel.standardWindowButton(.miniaturizeButton)?.isHidden = true
        newPanel.standardWindowButton(.zoomButton)?.isHidden = true
        newPanel.contentViewController = hostingController
        newPanel.isMovableByWindowBackground = true

        self.panel = newPanel
        newPanel.makeKeyAndOrderFront(nil)
        newPanel.orderFrontRegardless()
    }

    func hide() {
        panel?.orderOut(nil)
    }

    func close() {
        panel?.close()
        panel = nil
    }
}
