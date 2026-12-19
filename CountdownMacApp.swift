import SwiftUI

@main
struct CountdownMacApp: App {
    @StateObject private var timerManager = TimerManager()
    @StateObject private var appCoordinator = AppCoordinator()

    var body: some Scene {
        WindowGroup("Countdown") {
            ContentView()
                .environmentObject(timerManager)
                .environmentObject(appCoordinator)
                .onAppear {
                    appCoordinator.configure(timerManager: timerManager)
                }
        }

        MenuBarExtra {
            MenuBarTimerView()
                .environmentObject(timerManager)
                .environmentObject(appCoordinator)
        } label: {
            Text(timerManager.menuBarTitle)
        }
        .menuBarExtraStyle(.window)
    }
}
