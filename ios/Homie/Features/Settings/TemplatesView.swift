import SwiftUI

struct TemplatesView: View {
    @EnvironmentObject private var store: AppStore
    @State private var showCreate = false

    private var connected: [TaskTemplate] { store.templates.filter(\.connected) }
    private var recommended: [TaskTemplate] { store.templates.filter { !$0.connected } }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                if !connected.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        SectionLabel(title: "Подключённые")
                        ForEach(connected) { TemplateCard(template: $0) }
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    SectionLabel(title: "Рекомендуем для вас")
                    if recommended.isEmpty {
                        Text("Все шаблоны уже подключены")
                            .foregroundStyle(.homieSecondary)
                            .padding(16)
                            .frame(maxWidth: .infinity)
                            .homieCard()
                    } else {
                        ForEach(recommended) { TemplateCard(template: $0) }
                    }
                }
            }
            .padding(16)
            .padding(.bottom, 80)
        }
        .homieScreenBackground(.homieGrouped)
        .navigationTitle("Шаблоны")
        .navigationBarTitleDisplayMode(.large)
        .safeAreaInset(edge: .bottom) {
            PrimaryButton(title: "Создать свой шаблон", systemImage: "plus") { showCreate = true }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(.ultraThinMaterial)
        }
        .sheet(isPresented: $showCreate) {
            TemplateEditorView()
        }
    }
}

private struct TemplateEditorView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var taskCount = 5

    var body: some View {
        NavigationStack {
            Form {
                Section("Название") { TextField("Например, Генеральная уборка", text: $title) }
                Section("Количество задач") { Stepper("\(taskCount)", value: $taskCount, in: 1...30) }
                Section("Повтор") { Text("Каждую неделю") }
            }
            .navigationTitle("Новый шаблон")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Отмена") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Создать") {
                        store.templates.append(TaskTemplate(title: title, taskCount: taskCount, frequency: "каждую неделю", connected: true))
                        dismiss()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
}

