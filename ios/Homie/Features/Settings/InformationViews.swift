import SwiftUI

struct PrivacyView: View {
    @EnvironmentObject private var store: AppStore
    @State private var analytics = false
    @State private var showReset = false

    var body: some View {
        Form {
            Section("Данные") {
                Toggle("Анонимная аналитика", isOn: $analytics).tint(.homieAccent)
                NavigationLink("Политика конфиденциальности") {
                    Text("Homie хранит данные локально и использует сервер только для синхронизации внутри квартиры.")
                        .padding()
                        .navigationTitle("Конфиденциальность")
                }
            }
            Section {
                Button("Сбросить данные", role: .destructive) { showReset = true }
            } footer: {
                Text("Вернёт задачи и чаты к демонстрационному состоянию.")
            }
        }
        .navigationTitle("Конфиденциальность")
        .confirmationDialog("Сбросить данные?", isPresented: $showReset) {
            Button("Сбросить", role: .destructive) { store.resetDemo() }
        }
    }
}

struct HelpView: View {
    var body: some View {
        List {
            Section {
                NavigationLink("Как назначаются задачи") {
                    HelpArticleView(title: "Как назначаются задачи", text: "Хоуми учитывает комнаты, сроки и предпочтения жильцов. Задачу всегда можно передать вручную.")
                }
                NavigationLink("Не приходят уведомления") {
                    HelpArticleView(title: "Не приходят уведомления", text: "Проверь разрешение на уведомления в настройках iPhone и включённые типы уведомлений внутри Homie.")
                }
                NavigationLink("Сообщить о проблеме") {
                    HelpArticleView(title: "Сообщить о проблеме", text: "Опиши проблему и шаги, после которых она появилась. В учебной версии сообщение сохраняется локально.")
                }
            }
        }
        .navigationTitle("Помощь и обратная связь")
    }
}

private struct HelpArticleView: View {
    var title: String
    var text: String

    var body: some View {
        ScrollView {
            Text(text)
                .font(.body)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
        }
        .homieScreenBackground(.homieGrouped)
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.large)
    }
}

struct AboutView: View {
    var body: some View {
        List {
            Section {
                LabeledContent("Версия", value: "1.0")
                LabeledContent("Платформа", value: "iOS 17+")
                LabeledContent("Клиент", value: "SwiftUI")
                LabeledContent("Backend", value: "Java + Spring Boot")
            }
            Section {
                Text("Homie помогает жильцам честно распределять домашние дела, договариваться и видеть состояние дома.")
                    .foregroundStyle(.homieSecondary)
            }
        }
        .navigationTitle("О приложении")
    }
}

