import SwiftUI

struct PrimaryButton: View {
    var title: String
    var systemImage: String?
    var role: ButtonRole?
    var isEnabled = true
    var accent = false
    var action: () -> Void

    var body: some View {
        Button(role: role, action: action) {
            HStack(spacing: 8) {
                Text(title)
                    .font(.body.weight(.medium))
                if let systemImage { Image(systemName: systemImage) }
            }
            .frame(maxWidth: .infinity)
            .frame(height: HomieMetric.buttonHeight)
            .foregroundStyle(isEnabled ? (accent ? Color.homieText : .white) : .white)
            .background(
                isEnabled ? (accent ? Color.homieAccent : Color.homieButton) : Color.homieDisabled,
                in: Capsule()
            )
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
        .accessibilityHint(isEnabled ? "" : "Заполните обязательные поля")
    }
}

struct RoundIconButton: View {
    var systemName: String
    var label: String
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.body.weight(.semibold))
                .frame(width: 40, height: 40)
        }
        .buttonStyle(.plain)
        .background(.ultraThinMaterial, in: Circle())
        .shadow(color: .black.opacity(0.05), radius: 12, y: 2)
        .accessibilityLabel(label)
    }
}

struct ProfilePill: View {
    var name: String
    var home: String

    var body: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(Color(.systemGray5))
                .frame(width: 32, height: 32)
                .overlay(Image(systemName: "person.fill").font(.caption).foregroundStyle(.secondary))
            VStack(alignment: .leading, spacing: 0) {
                Text(name).font(.body.weight(.semibold))
                Text(home).font(.footnote).foregroundStyle(.homieSecondary)
            }
        }
        .padding(.leading, 6)
        .padding(.trailing, 14)
        .padding(.vertical, 4)
        .background(.ultraThinMaterial, in: Capsule())
        .shadow(color: .black.opacity(0.05), radius: 12, y: 2)
    }
}

struct EmojiAvatar: View {
    var emoji: String
    var size: CGFloat = 48
    var green = false

    var body: some View {
        Circle()
            .fill(green ? Color.homieSoftGreen : Color.homieRaised)
            .frame(width: size, height: size)
            .overlay {
                if emoji.isEmpty {
                    Image(systemName: "person.fill")
                        .foregroundStyle(.homieSecondary)
                } else {
                    Text(emoji).font(.system(size: size * 0.52))
                }
            }
    }
}

struct SectionLabel: View {
    var title: String

    var body: some View {
        Text(title)
            .font(.callout)
            .foregroundStyle(.homieSecondary)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct EmptyStateView: View {
    var systemImage: String
    var title: String
    var message: String

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: systemImage)
                .font(.system(size: 52, weight: .semibold))
                .foregroundStyle(.homieSecondary)
            Text(title).font(.title3.weight(.semibold))
            Text(message)
                .font(.body)
                .foregroundStyle(.homieSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 32)
    }
}

struct TaskCard: View {
    var task: HomieTask
    var open: () -> Void
    var toggle: () -> Void

    private var background: Color {
        task.isOverdue ? .homieUrgentBackground : .homieSurface
    }

    private var strip: Color {
        task.isCompleted ? .homieSecondary : (task.urgent || task.isOverdue ? .homieTaskRed : .homieTaskGreen)
    }

    var body: some View {
        HStack(spacing: 10) {
            Rectangle()
                .fill(strip)
                .frame(width: 20)

            Button(action: open) {
                HStack(spacing: 10) {
                    EmojiAvatar(emoji: task.category.emoji)
                    VStack(alignment: .leading, spacing: 0) {
                        Text(task.title)
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(task.isOverdue ? Color.homieUrgent : Color.homieText)
                            .lineLimit(1)
                        Text(task.deadline.homieDeadlineText)
                            .font(.subheadline)
                            .foregroundStyle(task.urgent || task.isOverdue ? Color.homieUrgent : Color.homieSecondary)
                            .lineLimit(1)
                    }
                    Spacer(minLength: 0)
                }
            }
            .buttonStyle(.plain)

            Button(action: toggle) {
                Image(systemName: task.isCompleted ? "checkmark.square.fill" : "square")
                    .font(.system(size: 30, weight: .regular))
                    .foregroundStyle(task.isCompleted ? Color.homieAccent : (task.isOverdue ? Color.homieUrgent : Color.homieSecondary))
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(task.isCompleted ? "Вернуть задачу" : "Завершить задачу")
        }
        .frame(height: 70)
        .padding(.trailing, 10)
        .background(background)
        .clipShape(RoundedRectangle(cornerRadius: HomieMetric.cardRadius, style: .continuous))
        .accessibilityElement(children: .contain)
    }
}

extension Date {
    var homieDeadlineText: String {
        let calendar = Calendar.current
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ru_RU")
        formatter.dateFormat = "HH:mm"
        let time = formatter.string(from: self)
        if calendar.isDateInToday(self) { return "Сегодня до \(time)" }
        if calendar.isDateInYesterday(self) { return "Вчера до \(time)" }
        formatter.dateFormat = "d MMMM, HH:mm"
        return formatter.string(from: self)
    }

    var homieTimeText: String {
        formatted(date: .omitted, time: .shortened)
    }
}

