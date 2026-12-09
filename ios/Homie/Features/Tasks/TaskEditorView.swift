import SwiftUI

struct TaskEditorView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss

    private let original: HomieTask?
    @State private var title: String
    @State private var category: TaskCategory
    @State private var room: String
    @State private var deadline: Date
    @State private var details: String
    @State private var assignee: String

    init(editing task: HomieTask? = nil) {
        original = task
        _title = State(initialValue: task?.title ?? "")
        _category = State(initialValue: task?.category ?? .cleaning)
        _room = State(initialValue: task?.room ?? "Кухня-гостиная")
        _deadline = State(initialValue: task?.deadline ?? Calendar.current.date(byAdding: .hour, value: 3, to: Date()) ?? Date())
        _details = State(initialValue: task?.details ?? "")
        _assignee = State(initialValue: task?.assignee ?? "Макс")
    }

    private var isValid: Bool { !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    var body: some View {
        Form {
            Section("Название") {
                TextField("Например, помыть пол", text: $title)
                    .font(.body)
            }

            Section("Категория") {
                NavigationLink {
                    TaskCategoryPickerView(category: $category, room: $room)
                } label: {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(category.title)
                        Text(room).font(.footnote).foregroundStyle(.homieSecondary)
                    }
                }
            }

            Section("Дедлайн") {
                DatePicker("День и время", selection: $deadline, in: Date()..., displayedComponents: [.date, .hourAndMinute])
                    .tint(.homieAccent)
            }

            Section("Описание") {
                TextField("Добавить детали задачи", text: $details, axis: .vertical)
                    .lineLimit(3...6)
            }

            Section("Исполнители") {
                FlowLayout {
                    AssigneeChip(title: "Авто", symbol: "questionmark", selected: assignee == "Авто") { assignee = "Авто" }
                    ForEach(store.members) { member in
                        AssigneeChip(title: member.name, selected: assignee == member.name) { assignee = member.name }
                    }
                }
                .padding(.vertical, 6)
            }
        }
        .scrollContentBackground(.hidden)
        .background(Color.homieGrouped)
        .navigationTitle(original == nil ? "Новая задача" : "Редактирование")
        .navigationBarTitleDisplayMode(.large)
        .safeAreaInset(edge: .bottom) {
            PrimaryButton(title: original == nil ? "Создать задачу" : "Сохранить", isEnabled: isValid) {
                save()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(.ultraThinMaterial)
        }
        .homieNavigationStyle()
    }

    private func save() {
        let task = HomieTask(
            id: original?.id ?? UUID(),
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            category: category,
            room: room,
            deadline: deadline,
            details: details,
            assignee: assignee,
            status: original?.status ?? .pending,
            urgent: deadline.timeIntervalSinceNow < 3 * 60 * 60,
            overdue: original?.overdue ?? false
        )
        if original == nil { store.addTask(task) } else { store.updateTask(task) }
        dismiss()
    }
}

private struct AssigneeChip: View {
    var title: String
    var symbol: String?
    var selected: Bool
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Circle()
                    .fill(selected ? Color.homieButton : Color(.systemGray5))
                    .frame(width: 44, height: 44)
                    .overlay {
                        if let symbol {
                            Image(systemName: symbol).foregroundStyle(selected ? .white : .homieSecondary)
                        }
                    }
                    .overlay(Circle().stroke(selected ? Color.homieText : .clear, lineWidth: 2))
                Text(title)
                    .font(.subheadline.weight(selected ? .semibold : .regular))
                    .foregroundStyle(selected ? Color.homieText : Color.homieSecondary)
            }
        }
        .buttonStyle(.plain)
    }
}

private struct TaskCategoryPickerView: View {
    @Binding var category: TaskCategory
    @Binding var room: String
    private let rooms = ["Кухня-гостиная", "Моя комната", "Туалет", "Ванная", "Кухня", "Комната Вани и Лены"]

    var body: some View {
        Form {
            Section("Дело") {
                ForEach(TaskCategory.allCases) { item in
                    Button {
                        category = item
                    } label: {
                        HStack {
                            Text(item.emoji)
                            Text(item.title).foregroundStyle(.homieText)
                            Spacer()
                            if category == item { Image(systemName: "checkmark").foregroundStyle(.homieAccent) }
                        }
                    }
                }
            }
            Section("Комната") {
                ForEach(rooms, id: \.self) { item in
                    Button {
                        room = item
                    } label: {
                        HStack {
                            Text(item).foregroundStyle(.homieText)
                            Spacer()
                            if room == item { Image(systemName: "checkmark").foregroundStyle(.homieAccent) }
                        }
                    }
                }
            }
        }
        .navigationTitle("Категория")
        .navigationBarTitleDisplayMode(.inline)
    }
}

