import Foundation

enum TaskCategory: String, Codable, CaseIterable, Identifiable, Hashable {
    case cleaning = "CLEANING"
    case shopping = "SHOPPING"
    case plants = "PLANTS"
    case laundry = "LAUNDRY"
    case bathroom = "BATHROOM"
    case home = "HOME"

    var id: Self { self }

    var title: String {
        switch self {
        case .cleaning: "Уборка"
        case .shopping: "Покупки"
        case .plants: "Растения"
        case .laundry: "Стирка"
        case .bathroom: "Ванная"
        case .home: "По дому"
        }
    }

    var emoji: String {
        switch self {
        case .cleaning: "🧽"
        case .shopping: "🛒"
        case .plants: "🪴"
        case .laundry: "🧺"
        case .bathroom: "🛁"
        case .home: "🗑️"
        }
    }
}

enum TaskStatus: String, Codable, Hashable {
    case pending = "PENDING"
    case completed = "COMPLETED"
    case proposed = "PROPOSED"
}

struct HomieTask: Identifiable, Codable, Hashable {
    var id: UUID
    var title: String
    var category: TaskCategory
    var room: String
    var deadline: Date
    var details: String
    var assignee: String
    var status: TaskStatus
    var urgent: Bool
    var overdue: Bool

    init(
        id: UUID = UUID(),
        title: String,
        category: TaskCategory,
        room: String,
        deadline: Date,
        details: String = "",
        assignee: String = "Макс",
        status: TaskStatus = .pending,
        urgent: Bool = false,
        overdue: Bool = false
    ) {
        self.id = id
        self.title = title
        self.category = category
        self.room = room
        self.deadline = deadline
        self.details = details
        self.assignee = assignee
        self.status = status
        self.urgent = urgent
        self.overdue = overdue
    }

    var isOverdue: Bool { status == .pending && overdue }
    var isCompleted: Bool { status == .completed }
}

struct Member: Identifiable, Codable, Hashable {
    var id: UUID
    var name: String
    var contribution: Int

    init(id: UUID = UUID(), name: String, contribution: Int) {
        self.id = id
        self.name = name
        self.contribution = contribution
    }
}

enum ChatKind: String, Codable, Hashable {
    case home = "HOME"
    case homie = "HOMIE"
    case direct = "DIRECT"
}

struct ChatSummary: Identifiable, Codable, Hashable {
    var id: UUID
    var title: String
    var preview: String
    var time: String
    var kind: ChatKind
    var personName: String?

    init(id: UUID = UUID(), title: String, preview: String, time: String, kind: ChatKind, personName: String? = nil) {
        self.id = id
        self.title = title
        self.preview = preview
        self.time = time
        self.kind = kind
        self.personName = personName
    }
}

enum MessageAuthor: String, Codable, Hashable {
    case me = "ME"
    case homie = "HOMIE"
    case member = "MEMBER"
}

struct ChatMessage: Identifiable, Codable, Hashable {
    var id: UUID
    var chatId: UUID
    var author: MessageAuthor
    var authorName: String
    var text: String
    var sentAt: Date
    var delivered: Bool

    init(
        id: UUID = UUID(),
        chatId: UUID,
        author: MessageAuthor,
        authorName: String,
        text: String,
        sentAt: Date = Date(),
        delivered: Bool = true
    ) {
        self.id = id
        self.chatId = chatId
        self.author = author
        self.authorName = authorName
        self.text = text
        self.sentAt = sentAt
        self.delivered = delivered
    }
}

struct RoomStatistic: Identifiable, Codable, Hashable {
    var id: UUID
    var name: String
    var cleanliness: Int

    init(id: UUID = UUID(), name: String, cleanliness: Int) {
        self.id = id
        self.name = name
        self.cleanliness = cleanliness
    }
}

struct HomieNotification: Identifiable, Hashable {
    var id = UUID()
    var emoji: String
    var title: String
    var subtitle: String
    var time: String
    var unread: Bool
}

struct TaskTemplate: Identifiable, Hashable {
    var id = UUID()
    var title: String
    var taskCount: Int
    var frequency: String
    var connected: Bool
}

struct BootstrapPayload: Codable {
    var tasks: [HomieTask]
    var chats: [ChatSummary]
    var messages: [ChatMessage]
    var rooms: [RoomStatistic]
    var members: [Member]
}

struct HouseholdProfile: Codable, Hashable {
    var name: String
    var code: String
    var userName: String
}

enum SampleData {
    static let homeChatId = UUID(uuidString: "11111111-1111-1111-1111-111111111111")!
    static let homieChatId = UUID(uuidString: "22222222-2222-2222-2222-222222222222")!
    static let vanyaChatId = UUID(uuidString: "33333333-3333-3333-3333-333333333333")!
    static let lenaChatId = UUID(uuidString: "44444444-4444-4444-4444-444444444444")!

    static var tasks: [HomieTask] {
        let calendar = Calendar.current
        let now = Date()
        let today14 = calendar.date(bySettingHour: 14, minute: 0, second: 0, of: now) ?? now
        let today20 = calendar.date(bySettingHour: 20, minute: 0, second: 0, of: now) ?? now
        let today22 = calendar.date(bySettingHour: 22, minute: 0, second: 0, of: now) ?? now
        let yesterday21 = calendar.date(byAdding: .day, value: -1, to: calendar.date(bySettingHour: 21, minute: 0, second: 0, of: now) ?? now) ?? now
        return [
            HomieTask(title: "Помыть посуду", category: .cleaning, room: "Кухня-гостиная", deadline: today14, details: "Помыть посуду после обеда", urgent: true),
            HomieTask(title: "Купить продукты", category: .shopping, room: "По дому", deadline: today22, details: "Нужно купить продукты на неделю: молоко, яйца, овощи и крупы"),
            HomieTask(title: "Вынести мусор", category: .home, room: "Кухня-гостиная", deadline: yesterday21, details: "Забрать пакеты из кухни", urgent: true, overdue: true),
            HomieTask(title: "Полить цветы", category: .plants, room: "Моя комната", deadline: today20, details: "Полить все растения у окна")
        ]
    }

    static let chats = [
        ChatSummary(id: homeChatId, title: "Чат дома с Хоуми", preview: "Предлагаю взять эту задачу Ване", time: "9:45", kind: .home),
        ChatSummary(id: homieChatId, title: "Хоуми", preview: "Сначала пропылесось пол, потом возьми серую тряпку…", time: "9:41", kind: .homie),
        ChatSummary(id: vanyaChatId, title: "Ваня", preview: "окей, отдыхай, но тогда завтра скину тебе…", time: "9:50", kind: .direct, personName: "Ваня"),
        ChatSummary(id: lenaChatId, title: "Лена", preview: "сорри, я на др сегодня", time: "10:15", kind: .direct, personName: "Лена")
    ]

    static var messages: [ChatMessage] {
        [
            ChatMessage(chatId: homeChatId, author: .homie, authorName: "Хоуми", text: "Ребята, у вас 5 задач на сегодня. Всё успеваете?"),
            ChatMessage(chatId: homieChatId, author: .homie, authorName: "Хоуми", text: "Привет! С чем я могу тебе помочь?", sentAt: Date().addingTimeInterval(-120)),
            ChatMessage(chatId: homieChatId, author: .me, authorName: "Макс", text: "Мне передали задачу помыть пол, а я не понимаю, какую тряпку брать и что делать с PetWash", sentAt: Date().addingTimeInterval(-60)),
            ChatMessage(chatId: homieChatId, author: .homie, authorName: "Хоуми", text: "Сначала пропылесось пол, потом возьми серую тряпку из ванной. Добавь 1 колпачок PetWash в ведро с тёплой водой, хорошо выжми тряпку и мой пол по комнатам 👌"),
            ChatMessage(chatId: vanyaChatId, author: .member, authorName: "Ваня", text: "Можешь сегодня взять мою задачу?", sentAt: Date().addingTimeInterval(-300)),
            ChatMessage(chatId: lenaChatId, author: .member, authorName: "Лена", text: "сорри, я на др сегодня", sentAt: Date().addingTimeInterval(-240))
        ]
    }

    static let rooms = [
        RoomStatistic(name: "Общий", cleanliness: 79),
        RoomStatistic(name: "Кухня", cleanliness: 82),
        RoomStatistic(name: "Спальня", cleanliness: 50),
        RoomStatistic(name: "Туалет", cleanliness: 100),
        RoomStatistic(name: "Гостиная", cleanliness: 13)
    ]

    static let members = [
        Member(name: "Я", contribution: 19),
        Member(name: "Ваня", contribution: 37),
        Member(name: "Лена", contribution: 44)
    ]
}

