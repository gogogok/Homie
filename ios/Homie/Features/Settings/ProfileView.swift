import SwiftUI

struct ProfileView: View {
    @EnvironmentObject private var store: AppStore
    private let likes = ["мыть пол", "снимать счётчики", "протирать пыль", "поливать цветы"]
    private let dislikes = ["пылесосить", "мыть плиту", "мыть унитаз", "разбирать шкаф"]
    private let achievements = [
        ("🧹", "Великий уборщик"), ("👑", "Принцесса порядка"), ("🧽", "Мастер посуды"),
        ("🌿", "Садовник"), ("🧺", "Король стирки"), ("🛒", "Добытчик"),
        ("🗑️", "Повелитель мусора"), ("🛁", "Магистр ванной"), ("🪟", "Чистые окна"),
        ("⏰", "Без опозданий"), ("🤝", "Помощник соседей"), ("🌟", "Звезда дома")
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                Circle()
                    .fill(Color(.systemGray5))
                    .frame(width: 124, height: 124)
                    .shadow(color: .black.opacity(0.08), radius: 12, y: 6)
                    .overlay(Image(systemName: "person.fill").font(.largeTitle).foregroundStyle(.homieSecondary))
                Text(store.userName).font(.title)

                PreferenceBlock(title: "Нравится", values: likes)
                PreferenceBlock(title: "Не нравится", values: dislikes)

                VStack(alignment: .leading, spacing: 8) {
                    SectionLabel(title: "Достижения")
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 8) {
                        ForEach(achievements.indices, id: \.self) { index in
                            AchievementCard(emoji: achievements[index].0, title: achievements[index].1)
                        }
                    }
                }
            }
            .padding(16)
        }
        .homieScreenBackground(.homieGrouped)
        .navigationTitle("Мой профиль")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink {
                    EditProfileView()
                } label: {
                    Image(systemName: "pencil")
                }
                .accessibilityLabel("Редактировать профиль")
            }
        }
    }
}

private struct PreferenceBlock: View {
    var title: String
    var values: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionLabel(title: title)
            FlowLayout {
                ForEach(values, id: \.self) { HomieChip(title: $0) }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct AchievementCard: View {
    var emoji: String
    var title: String

    var body: some View {
        VStack(spacing: 6) {
            Circle()
                .fill(Color.homieSurface)
                .frame(width: 40, height: 40)
                .overlay(Text(emoji))
            Text(title)
                .font(.caption)
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity, minHeight: 96)
        .background(Color.homieRaised, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

private struct EditProfileView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""

    var body: some View {
        Form {
            Section("Имя") {
                TextField("Имя", text: $name)
            }
            Section("Предпочтения") {
                Text("Отметь любимые и нелюбимые дела — Хоуми учтёт это при распределении задач.")
                    .foregroundStyle(.homieSecondary)
            }
        }
        .onAppear { name = store.userName }
        .navigationTitle("Редактирование")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Сохранить") {
                    store.userName = name
                    dismiss()
                }
                .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
            }
        }
    }
}

