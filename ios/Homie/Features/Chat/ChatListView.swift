import SwiftUI

private enum ChatListRoute: Hashable {
    case chat(UUID)
    case notifications
    case settings
}

struct ChatListView: View {
    @EnvironmentObject private var store: AppStore
    @State private var path: [ChatListRoute] = []

    var body: some View {
        NavigationStack(path: $path) {
            VStack(spacing: 0) {
                chatHeader

                ScrollView {
                    LazyVStack(spacing: 8) {
                        ForEach(store.chats) { chat in
                            Button {
                                path.append(.chat(chat.id))
                            } label: {
                                ChatRow(chat: chat)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 10)
                }
                .scrollIndicators(.hidden)
            }
            .background(Color.homieScreen)
            .navigationBarHidden(true)
            .navigationDestination(for: ChatListRoute.self) { route in
                switch route {
                case .chat(let id):
                    if let chat = store.chats.first(where: { $0.id == id }) {
                        ChatView(chat: chat)
                    } else {
                        ContentUnavailableView("Чат не найден", systemImage: "bubble.left")
                    }
                case .notifications:
                    NotificationsView()
                case .settings:
                    SettingsView()
                }
            }
            .onAppear { openRequestedChatIfNeeded() }
            .onChange(of: store.requestedChatID) { _, _ in openRequestedChatIfNeeded() }
        }
        .homieNavigationStyle()
    }

    private var chatHeader: some View {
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

            Text("Чаты")
                .font(.largeTitle.weight(.bold))
        }
        .padding(.horizontal, 16)
        .padding(.top, 6)
        .padding(.bottom, 10)
        .background(.ultraThinMaterial)
    }

    private func openRequestedChatIfNeeded() {
        guard let id = store.requestedChatID else { return }
        path = [.chat(id)]
        store.requestedChatID = nil
    }
}

private struct ChatRow: View {
    var chat: ChatSummary

    var body: some View {
        HStack(spacing: 10) {
            ChatAvatar(kind: chat.kind)
            VStack(alignment: .leading, spacing: 2) {
                Text(chat.title)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(.homieText)
                    .lineLimit(1)
                Text(chat.preview)
                    .font(.footnote)
                    .foregroundStyle(.homieSecondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 4)
            Text(chat.time)
                .font(.caption)
                .foregroundStyle(.homieSecondary)
        }
        .padding(12)
        .frame(height: 68)
        .background(Color.homieSurface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

struct ChatAvatar: View {
    var kind: ChatKind
    var size: CGFloat = 44

    var body: some View {
        Circle()
            .fill(kind == .direct ? Color(.systemGray5) : Color.homieSoftGreen)
            .frame(width: size, height: size)
            .overlay {
                Image(systemName: symbol)
                    .font(.system(size: size * 0.43, weight: .semibold))
                    .foregroundStyle(.homieText)
            }
    }

    private var symbol: String {
        switch kind {
        case .home: "house.fill"
        case .homie: "sparkles"
        case .direct: "person.fill"
        }
    }
}

