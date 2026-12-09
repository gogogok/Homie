import SwiftUI

private enum StatisticsRoute: Hashable {
    case notifications
    case settings
}

struct StatisticsView: View {
    @EnvironmentObject private var store: AppStore
    @State private var period = "За всё время"
    @State private var path: [StatisticsRoute] = []

    var body: some View {
        NavigationStack(path: $path) {
            VStack(spacing: 0) {
                statisticsHeader

                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        if store.rooms.isEmpty {
                            EmptyStateView(
                                systemImage: "chart.bar.fill",
                                title: "Пока нет данных",
                                message: "Статистика появится после первых выполненных задач"
                            )
                            .padding(.top, 120)
                        } else {
                            cleanlinessSection
                            contributionSection
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 20)
                }
            }
            .background(Color.homieScreen)
            .navigationBarHidden(true)
            .navigationDestination(for: StatisticsRoute.self) { route in
                switch route {
                case .notifications:
                    NotificationsView()
                case .settings:
                    SettingsView()
                }
            }
        }
        .homieNavigationStyle()
    }

    private var statisticsHeader: some View {
        VStack(alignment: .leading, spacing: 12) {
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

            Text("Состояние дома")
                .font(.largeTitle.weight(.bold))
        }
        .padding(.horizontal, 16)
        .padding(.top, 6)
        .padding(.bottom, 10)
        .background(.ultraThinMaterial)
    }

    private var cleanlinessSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                Text("Насколько в доме")
                Text("чисто")
                    .padding(.horizontal, 4)
                    .background(Color.homieHighlight, in: RoundedRectangle(cornerRadius: 8))
            }
            .font(.title)

            Text("Уровень чистоты")
                .font(.title3.weight(.semibold))
                .padding(.top, 8)

            ForEach(store.rooms) { room in
                NavigationLink {
                    RoomStatisticDetailView(room: room)
                } label: {
                    CleanlinessRow(room: room)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var contributionSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Вклад жильцов")
                    .font(.title3.weight(.semibold))
                Spacer()
                Menu(period) {
                    ForEach(["За неделю", "За месяц", "За всё время"], id: \.self) { value in
                        Button(value) { period = value }
                    }
                }
                .font(.body)
                .foregroundStyle(.white)
                .padding(.horizontal, 14)
                .frame(height: 36)
                .background(Color.homieButton, in: Capsule())
            }

            ForEach(store.members) { member in
                MemberContributionCard(member: member)
            }
        }
    }
}

private struct CleanlinessRow: View {
    var room: RoomStatistic

    var body: some View {
        HStack(spacing: 8) {
            Text(room.name)
                .font(.body)
                .padding(.horizontal, 12)
                .frame(height: 34)
                .background(Color.homieSurface, in: Capsule())
            Circle()
                .fill(Color.homieSurface)
                .frame(width: 34, height: 34)
                .overlay(Image(systemName: "questionmark").font(.body.weight(.semibold)).foregroundStyle(.homieSecondary))
            Spacer(minLength: 10)
            ProgressCapsule(value: room.cleanliness)
                .frame(width: 174, height: 34)
        }
    }
}

struct ProgressCapsule: View {
    var value: Int

    private var color: Color {
        value < 30 ? .homieTaskRed : value < 70 ? .homieHighlight : .homieTaskGreen
    }

    private var textColor: Color {
        value < 30 ? .homieUrgent : value < 70 ? Color(red: 0.42, green: 0.36, blue: 0) : Color(red: 0.12, green: 0.36, blue: 0.16)
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.homieProgressTrack)
                Capsule()
                    .fill(color)
                    .frame(width: max(30, geometry.size.width * CGFloat(value) / 100))
                Text("\(value)%")
                    .font(.callout)
                    .foregroundStyle(textColor)
                    .frame(maxWidth: .infinity)
            }
        }
    }
}

private struct MemberContributionCard: View {
    var member: Member

    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(Color(.systemGray5))
                .frame(width: 44, height: 44)
            VStack(alignment: .leading, spacing: 3) {
                Text(member.name).font(.body.weight(.semibold))
                Text("\(member.contribution)% от общего вклада")
                    .font(.footnote)
                    .foregroundStyle(.homieSecondary)
                ProgressView(value: Double(member.contribution), total: 100)
                    .tint(.homieSecondary)
            }
            Spacer()
            HStack(spacing: -7) {
                ForEach(["🧼", "👑", "🧚"], id: \.self) { emoji in
                    Circle()
                        .fill(.white)
                        .frame(width: 30, height: 30)
                        .overlay(Text(emoji).font(.caption))
                }
            }
        }
        .padding(12)
        .background(Color.homieSurface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

private struct RoomStatisticDetailView: View {
    var room: RoomStatistic

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(room.cleanliness >= 70 ? "Всё отлично" : room.cleanliness >= 40 ? "Нужна уборка" : "Пора навести порядок")
                        .font(.title.weight(.bold))
                    Text("Чистота комнаты — \(room.cleanliness)%")
                        .font(.body)
                        .foregroundStyle(.homieSecondary)
                    ProgressCapsule(value: room.cleanliness)
                        .frame(height: 38)
                }
                .padding(16)
                .homieCard()

                Text("Что влияет на состояние")
                    .font(.title3.weight(.semibold))
                Label("Своевременное выполнение задач", systemImage: "checkmark.circle.fill")
                Label("Регулярная уборка", systemImage: "sparkles")
                Label("Помощь друг другу", systemImage: "person.2.fill")
            }
            .padding(16)
        }
        .homieScreenBackground(.homieGrouped)
        .navigationTitle(room.name)
        .navigationBarTitleDisplayMode(.large)
    }
}

