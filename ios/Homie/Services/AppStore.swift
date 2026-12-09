import Foundation

@MainActor
final class AppStore: ObservableObject {
    @Published var tasks: [HomieTask]
    @Published var chats: [ChatSummary]
    @Published var messages: [ChatMessage]
    @Published var rooms: [RoomStatistic]
    @Published var members: [Member]
    @Published var notifications: [HomieNotification]
    @Published var templates: [TaskTemplate]
    @Published var selectedTab = 0
    @Published var requestedChatID: UUID?
    @Published var isSyncing = false
    @Published var syncMessage: String?

    @Published var userName = UserDefaults.standard.string(forKey: "homie.userName") ?? "Макс" {
        didSet { UserDefaults.standard.set(userName, forKey: "homie.userName") }
    }
    @Published var homeName = UserDefaults.standard.string(forKey: "homie.homeName") ?? "Наш домик" {
        didSet { UserDefaults.standard.set(homeName, forKey: "homie.homeName") }
    }

    private let api = APIClient()

    init() {
        tasks = Self.load([HomieTask].self, key: "homie.tasks") ?? SampleData.tasks
        messages = Self.load([ChatMessage].self, key: "homie.messages") ?? SampleData.messages
        chats = SampleData.chats
        rooms = SampleData.rooms
        members = SampleData.members
        notifications = [
            HomieNotification(emoji: "🧹", title: "Просьба о помощи!", subtitle: "Лена просит тебя взять задачу «Помыть пол»", time: "9:00", unread: true),
            HomieNotification(emoji: "", title: "Лена приняла запрос", subtitle: "Задача «Убрать мусор» передана Лене", time: "8:40", unread: false),
            HomieNotification(emoji: "🧹", title: "Просьба о помощи!", subtitle: "Ваня просит тебя взять задачу «Купить продукты»", time: "Вчера", unread: false),
            HomieNotification(emoji: "🏠", title: "Напоминание", subtitle: "У тебя 1 задача на сегодня", time: "Вчера", unread: false)
        ]
        templates = [
            TaskTemplate(title: "Минимум по дому", taskCount: 6, frequency: "каждую неделю", connected: true),
            TaskTemplate(title: "Еженедельная уборка", taskCount: 8, frequency: "каждую неделю", connected: false),
            TaskTemplate(title: "Ванная и туалет", taskCount: 5, frequency: "каждую неделю", connected: false),
            TaskTemplate(title: "Чистая кухня", taskCount: 7, frequency: "каждую неделю", connected: false)
        ]
    }

    var pendingTasks: [HomieTask] { tasks.filter { !$0.isCompleted } }
    var completedTasks: [HomieTask] { tasks.filter(\.isCompleted) }

    func sync() async {
        guard !isSyncing else { return }
        isSyncing = true
        defer { isSyncing = false }
        do {
            let payload = try await api.fetchBootstrap()
            tasks = payload.tasks
            chats = payload.chats
            messages = payload.messages
            rooms = payload.rooms
            members = payload.members
            syncMessage = nil
            persist()
        } catch {
            syncMessage = "Офлайн-режим: изменения сохраняются на устройстве"
        }
    }

    func addTask(_ task: HomieTask) {
        tasks.insert(task, at: 0)
        persist()
        Task {
            guard let remote = try? await api.createTask(task) else { return }
            if let index = tasks.firstIndex(where: { $0.id == task.id }) { tasks[index] = remote }
            persist()
        }
    }

    func updateTask(_ task: HomieTask) {
        guard let index = tasks.firstIndex(where: { $0.id == task.id }) else { return }
        tasks[index] = task
        persist()
        Task { _ = try? await api.updateTask(task) }
    }

    func toggleCompletion(id: UUID) {
        guard let index = tasks.firstIndex(where: { $0.id == id }) else { return }
        tasks[index].status = tasks[index].isCompleted ? .pending : .completed
        let completed = tasks[index].isCompleted
        persist()
        Task { _ = try? await api.completeTask(id: id, completed: completed) }
    }

    func send(text: String, to chat: ChatSummary) {
        let message = ChatMessage(chatId: chat.id, author: .me, authorName: userName, text: text)
        messages.append(message)
        persist()
        Task {
            _ = try? await api.sendMessage(message)
            guard chat.kind == .homie else { return }
            try? await Task.sleep(for: .milliseconds(550))
            messages.append(ChatMessage(
                chatId: chat.id,
                author: .homie,
                authorName: "Хоуми",
                text: HomieAssistant.answer(to: text)
            ))
            persist()
        }
    }

    func messages(for chat: ChatSummary) -> [ChatMessage] {
        messages.filter { $0.chatId == chat.id }.sorted { $0.sentAt < $1.sentAt }
    }

    func connectTemplate(id: UUID) {
        guard let index = templates.firstIndex(where: { $0.id == id }) else { return }
        templates[index].connected.toggle()
    }

    func joinHome(code: String, userName: String) async -> String? {
        do {
            let profile = try await api.joinHousehold(code: code, userName: userName)
            apply(profile)
            return nil
        } catch let error as APIError {
            if case .server(400) = error {
                return "Код не подошёл. Проверь символы и попробуй снова."
            }
        } catch {
            // The local demo remains available when the development API is not running.
        }

        guard code.caseInsensitiveCompare("BREN8502") == .orderedSame else {
            return "Код не подошёл. Проверь символы и попробуй снова."
        }
        apply(HouseholdProfile(name: "Наш домик", code: "BREN8502", userName: userName))
        syncMessage = "Офлайн-режим: квартира сохранена на устройстве"
        return nil
    }

    func createHome(name: String, userName: String, emails: [String]) async {
        do {
            let profile = try await api.createHousehold(name: name, userName: userName, emails: emails)
            apply(profile)
        } catch {
            apply(HouseholdProfile(name: name, code: "BREN8502", userName: userName))
            syncMessage = "Офлайн-режим: квартира сохранена на устройстве"
        }
    }

    func resetDemo() {
        tasks = SampleData.tasks
        messages = SampleData.messages
        rooms = SampleData.rooms
        persist()
    }

    private func persist() {
        Self.save(tasks, key: "homie.tasks")
        Self.save(messages, key: "homie.messages")
    }

    private func apply(_ profile: HouseholdProfile) {
        userName = profile.userName
        homeName = profile.name
    }

    private static func load<T: Decodable>(_ type: T.Type, key: String) -> T? {
        guard let data = UserDefaults.standard.data(forKey: key) else { return nil }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try? decoder.decode(type, from: data)
    }

    private static func save<T: Encodable>(_ value: T, key: String) {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        if let data = try? encoder.encode(value) { UserDefaults.standard.set(data, forKey: key) }
    }
}

enum HomieAssistant {
    static func answer(to question: String) -> String {
        let lowercased = question.lowercased()
        if lowercased.contains("пол") || lowercased.contains("petwash") {
            return "Сначала пропылесось пол, потом возьми серую тряпку из ванной. Добавь 1 колпачок PetWash в ведро с тёплой водой, хорошо выжми тряпку и мой пол по комнатам 👌"
        }
        if lowercased.contains("задач") {
            return "Разбей дело на маленькие шаги и начни с самого короткого. Если не успеваешь, попроси жильцов о помощи — я подскажу, кому передать задачу."
        }
        return "Я рядом! Расскажи чуть подробнее, с каким домашним делом нужна помощь, и я предложу понятный план."
    }
}

