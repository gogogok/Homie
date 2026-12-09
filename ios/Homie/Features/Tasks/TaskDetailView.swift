import SwiftUI

struct TaskDetailView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss
    var taskID: UUID
    @State private var showTransfer = false

    private var task: HomieTask? { store.tasks.first { $0.id == taskID } }

    var body: some View {
        Group {
            if let task {
                ScrollView {
                    VStack(alignment: .leading, spacing: 22) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(task.title)
                                .font(.largeTitle.weight(.bold))
                            Text(task.deadline.homieDeadlineText)
                                .font(.title)
                        }

                        VStack(alignment: .leading, spacing: 8) {
                            SectionLabel(title: "Описание")
                            Text(task.details.isEmpty ? "Описание не добавлено" : task.details)
                                .font(.body)
                                .foregroundStyle(task.details.isEmpty ? .homieSecondary : .homieText)
                                .padding(16)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .homieCard()
                        }

                        VStack(alignment: .leading, spacing: 8) {
                            SectionLabel(title: "Категория")
                            VStack(spacing: 5) {
                                EmojiAvatar(emoji: task.category.emoji, size: 64)
                                Text(task.category.title.lowercased())
                                    .font(.caption)
                                    .foregroundStyle(.homieSecondary)
                            }
                        }
                    }
                    .padding(16)
                }
                .safeAreaInset(edge: .bottom) {
                    VStack(spacing: 10) {
                        HStack(spacing: 10) {
                            Button("Передать задание") { showTransfer = true }
                                .buttonStyle(.bordered)
                                .buttonBorderShape(.capsule)
                                .controlSize(.large)
                                .frame(maxWidth: .infinity)
                            Button("Чат с Хоуми") {
                                store.requestedChatID = SampleData.homieChatId
                                store.selectedTab = 1
                            }
                            .buttonStyle(.bordered)
                            .buttonBorderShape(.capsule)
                            .controlSize(.large)
                            .frame(maxWidth: .infinity)
                        }
                        PrimaryButton(
                            title: task.isCompleted ? "Вернуть в задачи" : "Завершить задачу",
                            accent: !task.isCompleted
                        ) {
                            store.toggleCompletion(id: task.id)
                            dismiss()
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(.ultraThinMaterial)
                }
                .navigationTitle("")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        NavigationLink {
                            TaskEditorView(editing: task)
                        } label: {
                            Image(systemName: "pencil")
                        }
                        .accessibilityLabel("Редактировать")
                    }
                }
                .sheet(isPresented: $showTransfer) {
                    TransferTaskView(task: task)
                        .presentationDetents([.medium])
                        .presentationDragIndicator(.visible)
                }
            } else {
                ContentUnavailableView("Задача не найдена", systemImage: "exclamationmark.triangle")
            }
        }
        .homieScreenBackground(.homieGrouped)
        .homieNavigationStyle()
    }
}

private struct TransferTaskView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss
    @State private var selected = "Ваня"
    var task: HomieTask

    var body: some View {
        NavigationStack {
            Form {
                Section("Кому передать") {
                    Picker("Жилец", selection: $selected) {
                        ForEach(store.members.filter { $0.name != "Я" }) { member in
                            Text(member.name).tag(member.name)
                        }
                    }
                    .pickerStyle(.inline)
                }
            }
            .navigationTitle("Попросить о помощи")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отмена") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Отправить") {
                        var updated = task
                        updated.assignee = selected
                        updated.status = .proposed
                        store.updateTask(updated)
                        dismiss()
                    }
                }
            }
        }
    }
}

