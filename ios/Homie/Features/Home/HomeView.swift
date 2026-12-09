import SwiftUI

private enum HomeRoute: Hashable {
    case newTask
    case task(UUID)
    case notifications
    case settings
}

enum TaskListFilter: String, CaseIterable, Identifiable {
    case today = "Сегодня"
    case period = "На период"
    case completed = "Выполненные"

    var id: Self { self }
}

struct HomeView: View {
    @EnvironmentObject private var store: AppStore
    @State private var path: [HomeRoute] = []
    @State private var filter: TaskListFilter = .today
    @State private var urgentOnly = false
    @State private var showFilter = false

    private var visibleTasks: [HomieTask] {
        store.tasks.filter { task in
            let statusMatches = filter == .completed ? task.isCompleted : !task.isCompleted
            return statusMatches && (!urgentOnly || task.urgent || task.isOverdue)
        }
    }

    var body: some View {
        NavigationStack(path: $path) {
            VStack(spacing: 0) {
                homeHeader

                ScrollView {
                    LazyVStack(spacing: 10) {
                        if visibleTasks.isEmpty {
                            EmptyStateView(
                                systemImage: filter == .completed ? "checkmark.circle.fill" : "list.bullet.clipboard",
                                title: filter == .completed ? "Выполненных задач пока нет" : "На сегодня всё!",
                                message: filter == .completed ? "Завершённые дела появятся здесь" : "Можно отдохнуть или добавить новое дело"
                            )
                            .padding(.top, 80)
                        } else {
                            ForEach(visibleTasks) { task in
                                TaskCard(task: task) {
                                    path.append(.task(task.id))
                                } toggle: {
                                    withAnimation(.easeInOut(duration: 0.2)) { store.toggleCompletion(id: task.id) }
                                }
                            }
                        }
                    }
                    .padding(16)
                    .padding(.bottom, 66)
                }
                .scrollIndicators(.hidden)
            }
            .background(Color.homieScreen)
            .navigationBarHidden(true)
            .overlay(alignment: .bottomTrailing) {
                Button {
                    path.append(.newTask)
                } label: {
                    Label("Добавить задачу", systemImage: "plus")
                        .font(.body.weight(.medium))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 18)
                        .frame(height: 50)
                        .background(Color.homieButton, in: Capsule())
                        .shadow(color: .black.opacity(0.08), radius: 12, y: 4)
                }
                .buttonStyle(.plain)
                .padding(.trailing, 16)
                .padding(.bottom, 8)
            }
            .navigationDestination(for: HomeRoute.self) { route in
                switch route {
                case .newTask:
                    TaskEditorView()
                case .task(let id):
                    TaskDetailView(taskID: id)
                case .notifications:
                    NotificationsView()
                case .settings:
                    SettingsView()
                }
            }
            .sheet(isPresented: $showFilter) {
                TaskFilterView(filter: $filter, urgentOnly: $urgentOnly)
                    .presentationDetents([.height(410)])
                    .presentationDragIndicator(.visible)
            }
        }
        .homieNavigationStyle()
    }

    private var homeHeader: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Button { path.append(.settings) } label: {
                    ProfilePill(name: store.userName, home: store.homeName)
                }
                .buttonStyle(.plain)
                Spacer()
                RoundIconButton(systemName: "bell", label: "Уведомления") {
                    path.append(.notifications)
                }
            }

            Text("Привет, \(store.userName)!")
                .font(.largeTitle.weight(.bold))

            HStack(alignment: .top, spacing: 8) {
                VStack(alignment: .leading, spacing: 0) {
                    HStack(spacing: 6) {
                        Text(filter == .completed ? "У тебя" : "У тебя")
                        Text(summaryCount)
                            .padding(.horizontal, 4)
                            .background(Color.homieHighlight, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                    }
                    Text(filter == .period ? "на период" : filter == .completed ? "в архиве" : "на сегодня")
                }
                .font(.title)

                Spacer(minLength: 0)
                Button { showFilter = true } label: {
                    Image(systemName: "line.3.horizontal.decrease")
                        .font(.title2)
                        .frame(width: 44, height: 44)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Фильтр задач")
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 6)
        .padding(.bottom, 10)
        .background(.ultraThinMaterial)
    }

    private var summaryCount: String {
        if filter == .completed { return "\(visibleTasks.count) выполнено" }
        if visibleTasks.isEmpty { return "пока нет задач" }
        let number = visibleTasks.count
        let suffix = number == 1 ? "задача" : (2...4).contains(number) ? "задачи" : "задач"
        return "\(number) \(suffix)"
    }
}

struct TaskFilterView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var filter: TaskListFilter
    @Binding var urgentOnly: Bool

    var body: some View {
        NavigationStack {
            Form {
                Section("Показывать") {
                    Picker("Период", selection: $filter) {
                        ForEach(TaskListFilter.allCases) { item in
                            Text(item.rawValue).tag(item)
                        }
                    }
                    .pickerStyle(.inline)

                    Toggle("Только срочные", isOn: $urgentOnly)
                        .tint(.homieAccent)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color.homieGrouped)
            .navigationTitle("Фильтр")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Готово") { dismiss() }
                }
            }
        }
    }
}

