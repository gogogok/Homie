import SwiftUI

struct NotificationsView: View {
    @EnvironmentObject private var store: AppStore

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 8) {
                if store.notifications.isEmpty {
                    EmptyStateView(
                        systemImage: "bell.slash.fill",
                        title: "Уведомлений пока нет",
                        message: "Здесь появятся напоминания и просьбы жильцов"
                    )
                    .padding(.top, 120)
                } else {
                    ForEach(store.notifications) { notification in
                        NotificationCard(notification: notification)
                    }
                }
            }
            .padding(16)
        }
        .homieScreenBackground(.homieGrouped)
        .navigationTitle("Уведомления")
        .navigationBarTitleDisplayMode(.large)
        .homieNavigationStyle()
    }
}

private struct NotificationCard: View {
    var notification: HomieNotification

    var body: some View {
        HStack(spacing: 12) {
            EmojiAvatar(emoji: notification.emoji, size: 52, green: notification.emoji == "🏠")
            VStack(alignment: .leading, spacing: 1) {
                Text(notification.title)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(.homieText)
                Text(notification.subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.homieSecondary)
                    .lineLimit(2)
            }
            Spacer(minLength: 2)
            Text(notification.time)
                .font(.subheadline)
                .foregroundStyle(.homieSecondary)
        }
        .padding(10)
        .background(notification.unread ? Color.homieUnread : Color.homieRaised)
        .clipShape(RoundedRectangle(cornerRadius: HomieMetric.cardRadius, style: .continuous))
    }
}

