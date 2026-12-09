import SwiftUI

struct ChatView: View {
    @EnvironmentObject private var store: AppStore
    @State private var draft = ""
    @FocusState private var isFocused: Bool
    var chat: ChatSummary

    private var chatMessages: [ChatMessage] { store.messages(for: chat) }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 10) {
                    Text("Сегодня")
                        .font(.footnote)
                        .foregroundStyle(.homieSecondary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 5)
                        .background(Color(.systemGray5), in: Capsule())
                        .padding(.vertical, 6)

                    if chatMessages.isEmpty {
                        EmptyStateView(
                            systemImage: "bubble.left.and.bubble.right.fill",
                            title: "Сообщений пока нет",
                            message: "Напиши первым — Хоуми тоже подключится к разговору"
                        )
                        .padding(.top, 100)
                    } else {
                        ForEach(chatMessages) { message in
                            MessageBubble(message: message, showAvatar: message.author != .me)
                                .id(message.id)
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
            }
            .scrollDismissesKeyboard(.interactively)
            .onAppear { scrollToBottom(proxy) }
            .onChange(of: chatMessages.count) { _, _ in scrollToBottom(proxy) }
        }
        .background(Color.homieGrouped)
        .safeAreaInset(edge: .bottom) {
            messageComposer
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                HStack(spacing: 8) {
                    ChatAvatar(kind: chat.kind, size: 32)
                    Text(chat.title).font(.headline)
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button("Очистить историю", role: .destructive) { }
                    Button("О чате") { }
                } label: {
                    Image(systemName: "ellipsis")
                }
            }
        }
        .homieNavigationStyle()
    }

    private var messageComposer: some View {
        HStack(spacing: 8) {
            Button { } label: {
                Image(systemName: "paperclip")
                    .font(.title3)
                    .foregroundStyle(.homieSecondary)
                    .frame(width: 34, height: 34)
            }
            .buttonStyle(.plain)

            TextField("Напиши сообщение...", text: $draft, axis: .vertical)
                .lineLimit(1...4)
                .focused($isFocused)
                .foregroundStyle(.white)
                .submitLabel(.send)
                .onSubmit(send)

            Button(action: send) {
                Image(systemName: "arrow.right")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(.white)
                    .frame(width: 34, height: 34)
                    .background(Color.homieSecondary, in: Circle())
            }
            .buttonStyle(.plain)
            .disabled(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            .accessibilityLabel("Отправить")
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(Color.homieButton, in: Capsule())
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(Color.homieGrouped)
    }

    private func send() {
        let text = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        draft = ""
        store.send(text: text, to: chat)
    }

    private func scrollToBottom(_ proxy: ScrollViewProxy) {
        guard let id = chatMessages.last?.id else { return }
        withAnimation { proxy.scrollTo(id, anchor: .bottom) }
    }
}

private struct MessageBubble: View {
    var message: ChatMessage
    var showAvatar: Bool

    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            if message.author == .me { Spacer(minLength: 62) }

            if showAvatar {
                ChatAvatar(kind: message.author == .homie ? .homie : .direct, size: 30)
            }

            VStack(alignment: message.author == .me ? .trailing : .leading, spacing: 3) {
                if message.author != .me {
                    Text(message.authorName)
                        .font(.body.weight(.semibold))
                }
                VStack(alignment: .trailing, spacing: 2) {
                    Text(message.text)
                        .font(.body)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text(message.sentAt.homieTimeText)
                        .font(.caption2)
                        .foregroundStyle(message.author == .me ? Color.white.opacity(0.65) : Color.homieSecondary)
                }
                .foregroundStyle(message.author == .me ? Color.white : Color.homieText)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(message.author == .me ? Color.homieChatMine : Color.homieChat)
                .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))

                if !message.delivered {
                    Text("Не отправлено · Повторить")
                        .font(.caption)
                        .foregroundStyle(.homieUrgent)
                }
            }
            .frame(maxWidth: 292, alignment: message.author == .me ? .trailing : .leading)

            if message.author != .me { Spacer(minLength: 52) }
        }
        .frame(maxWidth: .infinity)
    }
}

