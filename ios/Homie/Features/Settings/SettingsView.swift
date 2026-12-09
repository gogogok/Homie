import SwiftUI

struct SettingsView: View {
    @AppStorage("homie.hasCompletedOnboarding") private var hasCompletedOnboarding = true
    @State private var newTasks = true
    @State private var reminders = true
    @State private var homeChanges = true
    @State private var showLeaveConfirmation = false

    var body: some View {
        Form {
            Section {
                NavigationLink {
                    ProfileView()
                } label: {
                    SettingsHeroRow(
                        title: "Мой профиль",
                        subtitle: "Тут можно настроить предпочтения и посмотреть свои достижения",
                        avatar: true
                    )
                }

                NavigationLink {
                    HomeSettingsView()
                } label: {
                    SettingsHeroRow(
                        title: "Настройки дома",
                        subtitle: "Здесь все настройки дома: комнаты, жильцы, шаблоны",
                        avatar: false
                    )
                }
            }

            Section("Уведомления") {
                Toggle("Новые задачи", isOn: $newTasks).tint(.homieAccent)
                Toggle("Напоминания", isOn: $reminders).tint(.homieAccent)
                Toggle("Изменения в квартире", isOn: $homeChanges).tint(.homieAccent)
            }

            Section("Другое") {
                NavigationLink("Конфиденциальность") { PrivacyView() }
                NavigationLink("Помощь и обратная связь") { HelpView() }
                NavigationLink("О приложении") { AboutView() }
                Button("Выйти из квартиры", role: .destructive) { showLeaveConfirmation = true }
            }
        }
        .scrollContentBackground(.hidden)
        .homieScreenBackground(.homieGrouped)
        .navigationTitle("Настройки")
        .navigationBarTitleDisplayMode(.large)
        .confirmationDialog("Выйти из квартиры?", isPresented: $showLeaveConfirmation, titleVisibility: .visible) {
            Button("Выйти", role: .destructive) { hasCompletedOnboarding = false }
            Button("Отмена", role: .cancel) { }
        } message: {
            Text("Локальные данные сохранятся, но потребуется снова ввести код квартиры.")
        }
        .homieNavigationStyle()
    }
}

private struct SettingsHeroRow: View {
    var title: String
    var subtitle: String
    var avatar: Bool

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.title3.weight(.semibold))
                Text(subtitle)
                    .font(.footnote)
                    .foregroundStyle(.homieSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer()
            if avatar {
                Circle()
                    .fill(Color(.systemGray5))
                    .frame(width: 70, height: 70)
            }
        }
        .padding(.vertical, 6)
    }
}

