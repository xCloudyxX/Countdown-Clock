import SwiftUI

struct MainTimerView: View {
    @EnvironmentObject private var timerManager: TimerManager
    @EnvironmentObject private var appCoordinator: AppCoordinator

    @State private var newTitle: String = ""
    @State private var newDate: Date = Calendar.current.date(byAdding: .day, value: 7, to: Date()) ?? Date()

    @State private var editTitle: String = ""
    @State private var editDate: Date = Date()

    var body: some View {
        ZStack {
            Image("AppWallpaper")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()

            Color.black.opacity(0.45)
                .ignoresSafeArea()

            NavigationSplitView {
                leftPanel
                    .scrollContentBackground(.hidden)
                    .background(Color.white.opacity(0.08))
            } detail: {
                rightPanel
                    .background(Color.white.opacity(0.06))
            }
        }
        .onAppear {
            syncEditor()
        }
    }

    private var leftPanel: some View {
        VStack(spacing: 12) {
            Text("Timers")
                .font(.title2.bold())
                .foregroundStyle(.white)

            List(selection: Binding(
                get: { timerManager.selectedTimerID },
                set: { newValue in
                    if let id = newValue {
                        timerManager.selectTimer(with: id)
                        syncEditor()
                    }
                }
            )) {
                ForEach(timerManager.timers) { item in
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(item.title)
                                .font(.headline)
                                .foregroundStyle(.white)

                            Text(timerManager.shortRemainingText(for: item))
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.7))
                        }

                        Spacer()

                        if item.isActive {
                            Text("Active")
                                .font(.caption2)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 3)
                                .background(.green.opacity(0.25))
                                .clipShape(Capsule())
                                .foregroundStyle(.white)
                        }
                    }
                    .tag(item.id)
                    .listRowBackground(Color.white.opacity(0.06))
                }
                .onDelete { indexSet in
                    let items = indexSet.map { timerManager.timers[$0] }
                    for item in items {
                        timerManager.deleteTimer(item)
                    }
                    syncEditor()
                }
            }

            Divider().overlay(.white.opacity(0.3))

            VStack(alignment: .leading, spacing: 10) {
                Text("Add Timer")
                    .font(.headline)
                    .foregroundStyle(.white)

                TextField("Label", text: $newTitle)
                    .textFieldStyle(.roundedBorder)

                DatePicker(
                    "Target Date",
                    selection: $newDate,
                    displayedComponents: [.date, .hourAndMinute]
                )
                .colorScheme(.dark)

                Button("Add Timer") {
                    let trimmed = newTitle.trimmingCharacters(in: .whitespacesAndNewlines)
                    guard !trimmed.isEmpty else { return }
                    timerManager.addTimer(title: trimmed, targetDate: newDate)
                    newTitle = ""
                    newDate = Calendar.current.date(byAdding: .day, value: 7, to: Date()) ?? Date()
                    syncEditor()
                }
                .buttonStyle(.borderedProminent)
            }
            .padding(.top, 8)
        }
        .padding()
        .frame(minWidth: 260)
    }

    @ViewBuilder
    private var rightPanel: some View {
        if let selected = timerManager.selectedTimer {
            VStack(alignment: .leading, spacing: 18) {
                Text("Timer Details")
                    .font(.largeTitle.bold())
                    .foregroundStyle(.white)

                Text(selected.title)
                    .font(.title2)
                    .foregroundStyle(.white)

                Text(timerManager.remainingText(for: selected))
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(.white)

                if selected.isExpired {
                    Text("Expired")
                        .foregroundStyle(.red)
                        .font(.headline)
                }

                Divider().overlay(.white.opacity(0.3))

                VStack(alignment: .leading, spacing: 12) {
                    Text("Edit Timer")
                        .font(.headline)
                        .foregroundStyle(.white)

                    TextField("Label", text: $editTitle)
                        .textFieldStyle(.roundedBorder)

                    DatePicker(
                        "Target Date",
                        selection: $editDate,
                        displayedComponents: [.date, .hourAndMinute]
                    )
                    .colorScheme(.dark)

                    HStack {
                        Button("Save Changes") {
                            let trimmed = editTitle.trimmingCharacters(in: .whitespacesAndNewlines)
                            guard !trimmed.isEmpty else { return }
                            timerManager.updateSelectedTimer(title: trimmed, targetDate: editDate)
                        }

                        Button("Start / Activate") {
                            timerManager.activateTimer(with: selected.id)
                        }

                        Button("Delete", role: .destructive) {
                            timerManager.deleteTimer(selected)
                            syncEditor()
                        }
                    }
                    .buttonStyle(.borderedProminent)

                    HStack {
                        Button("Show Floating Timer") {
                            appCoordinator.showFloatingPanel()
                        }

                        Button("Hide Floating Timer") {
                            appCoordinator.hideFloatingPanel()
                        }
                    }
                }

                Spacer()
            }
            .padding(24)
        } else {
            VStack {
                Text("No timer selected")
                    .font(.title2)
                    .foregroundStyle(.white.opacity(0.8))
            }
        }
    }

    private func syncEditor() {
        if let selected = timerManager.selectedTimer {
            editTitle = selected.title
            editDate = selected.targetDate
        }
    }
}
