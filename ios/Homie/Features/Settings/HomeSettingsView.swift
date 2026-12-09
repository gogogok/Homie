import SwiftUI
import UIKit

struct HomeSettingsView: View {
    @EnvironmentObject private var store: AppStore
    @State private var homeName = ""
    @State private var rooms = ["Кухня-гостиная", "Моя комната", "Туалет", "Ванная", "Кухня", "Комната Вани и Лены"]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 8) {
                    SectionLabel(title: "Имя дома")
                    TextField("Наш домик", text: $homeName)
                        .padding(16)
                        .frame(height: 64)
                        .background(Color.homieRaised, in: RoundedRectangle(cornerRadius: HomieMetric.fieldRadius))
                }

                VStack(alignment: .leading, spacing: 8) {
                    SectionLabel(title: "Комнаты")
                    FlowLayout {
                        ForEach(rooms, id: \.self) { room in HomieChip(title: room) }
                        HomieChip(title: "+ Добавить") { rooms.append("Новая комната") }
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    SectionLabel(title: "Жильцы")
                    HStack(spacing: 12) {
                        ForEach(store.members) { member in
                            VStack(spacing: 4) {
                                Circle().fill(Color(.systemGray5)).frame(width: 44, height: 44)
                                Text(member.name).font(.subheadline).foregroundStyle(.homieSecondary)
                            }
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        SectionLabel(title: "Шаблоны")
                        Spacer()
                        NavigationLink("Все") { TemplatesView() }
                            .font(.subheadline)
                    }
                    if let connected = store.templates.first(where: \.connected) {
                        TemplateCard(template: connected)
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    SectionLabel(title: "Код для входа в квартиру")
                    HStack {
                        Text("BREN8502").font(.title3.weight(.semibold))
                        Spacer()
                        Button("Скопировать") { UIPasteboard.general.string = "BREN8502" }
                            .foregroundStyle(.homieSecondary)
                    }
                    .padding(16)
                    .background(Color.homieRaised, in: RoundedRectangle(cornerRadius: HomieMetric.fieldRadius))
                }
            }
            .padding(16)
        }
        .onAppear { homeName = store.homeName }
        .onDisappear { if !homeName.isEmpty { store.homeName = homeName } }
        .homieScreenBackground(.homieGrouped)
        .navigationTitle("Настройки дома")
        .navigationBarTitleDisplayMode(.large)
    }
}

struct TemplateCard: View {
    @EnvironmentObject private var store: AppStore
    var template: TaskTemplate

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text(template.title).font(.title3.weight(.semibold))
                Text("\(template.taskCount) задач · \(template.frequency)")
                    .font(.footnote)
                    .foregroundStyle(.homieSecondary)
            }
            Spacer()
            Button {
                store.connectTemplate(id: template.id)
            } label: {
                Image(systemName: template.connected ? "xmark" : "plus")
                    .font(.title3.weight(.semibold))
                    .frame(width: 46, height: 46)
                    .background(Color.homieRaised, in: Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(template.connected ? "Отключить" : "Подключить")
        }
        .padding(16)
        .background(
            template.connected
                ? AnyShapeStyle(LinearGradient(colors: [.homieSoftGreen, .homieUnread], startPoint: .leading, endPoint: .trailing))
                : AnyShapeStyle(Color.homieRaised),
            in: RoundedRectangle(cornerRadius: 20, style: .continuous)
        )
    }
}

