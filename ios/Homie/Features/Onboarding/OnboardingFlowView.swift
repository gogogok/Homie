import SwiftUI
import UIKit

private enum OnboardingRoute: Hashable {
    case join
    case create
}

struct OnboardingFlowView: View {
    @State private var path: [OnboardingRoute] = []
    @State private var selected: OnboardingRoute?
    var completion: () -> Void

    var body: some View {
        NavigationStack(path: $path) {
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Привет, это Homie")
                        .font(.largeTitle.weight(.bold))
                    Text("Чем я могу помочь?")
                        .font(.title)
                }
                .padding(.top, 54)

                VStack(spacing: 10) {
                    OnboardingChoiceCard(
                        title: "Присоединиться к квартире",
                        subtitle: "Если есть код или приглашение",
                        systemImage: "key.fill",
                        selected: selected == .join
                    ) { selected = .join }

                    OnboardingChoiceCard(
                        title: "Создать новую квартиру",
                        subtitle: "Если ты первый жилец",
                        systemImage: "house.fill",
                        selected: selected == .create
                    ) { selected = .create }
                }
                .padding(.top, 30)

                Spacer()

                PrimaryButton(title: "Продолжить", isEnabled: selected != nil) {
                    if let selected { path.append(selected) }
                }
                .padding(.bottom, 18)
            }
            .padding(.horizontal, HomieMetric.screenPadding)
            .homieScreenBackground(.homieScreen)
            .navigationBarHidden(true)
            .navigationDestination(for: OnboardingRoute.self) { route in
                switch route {
                case .join: JoinHomeFlowView(completion: completion)
                case .create: CreateHomeFlowView(completion: completion)
                }
            }
        }
        .tint(.homieText)
    }
}

private struct OnboardingChoiceCard: View {
    var title: String
    var subtitle: String
    var systemImage: String
    var selected: Bool
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Circle()
                    .fill(.white)
                    .frame(width: 48, height: 48)
                    .overlay(Image(systemName: systemImage).font(.title3.weight(.semibold)))
                VStack(alignment: .leading, spacing: 0) {
                    Text(title)
                        .font(.title3.weight(.semibold))
                        .multilineTextAlignment(.leading)
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundStyle(.homieSecondary)
                }
                Spacer()
                if selected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.title2)
                        .foregroundStyle(.homieAccent)
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity, minHeight: 79)
            .background(Color.homieSurface, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(selected ? Color.homieAccent : .clear, lineWidth: 2)
            }
        }
        .buttonStyle(.plain)
    }
}

private struct JoinHomeFlowView: View {
    @EnvironmentObject private var store: AppStore
    @State private var step = 0
    @State private var code = ""
    @State private var name = ""
    @State private var validationMessage: String?
    @State private var isSubmitting = false
    var completion: () -> Void

    private var canContinue: Bool {
        !isSubmitting && (step == 0 ? code.count >= 7 : !name.trimmingCharacters(in: .whitespaces).isEmpty)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("шаг \(step + 1) из 2")
                .font(.subheadline.weight(.semibold))
                .frame(maxWidth: .infinity, alignment: .trailing)
                .padding(.top, 8)

            VStack(alignment: .leading, spacing: 6) {
                Text(step == 0 ? "Присоединиться\nк квартире" : "Как тебя зовут?")
                    .font(.largeTitle.weight(.bold))
                Text(step == 0 ? "Введи код для входа" : "Это имя увидят другие жильцы")
                    .font(.title)
            }
            .padding(.top, 24)

            VStack(alignment: .leading, spacing: 8) {
                if step == 0 {
                    TextField("ABCD1234", text: $code)
                        .textInputAutocapitalization(.characters)
                        .autocorrectionDisabled()
                } else {
                    TextField("Макс", text: $name)
                        .textContentType(.name)
                }
            }
            .font(.body)
            .padding(16)
            .frame(height: 64)
            .background(Color.homieSurface, in: RoundedRectangle(cornerRadius: HomieMetric.fieldRadius, style: .continuous))
            .padding(.top, 26)

            if let validationMessage {
                Text(validationMessage)
                    .font(.footnote)
                    .foregroundStyle(.homieUrgent)
                    .padding(.top, 8)
            }

            Spacer()

            PrimaryButton(title: isSubmitting ? "Подключаем..." : "Продолжить", isEnabled: canContinue) {
                if step == 0 {
                    guard code.uppercased() == "BREN8502" else {
                        validationMessage = "Код не подошёл. Проверь символы и попробуй снова."
                        return
                    }
                    validationMessage = nil
                    withAnimation { step = 1 }
                } else {
                    Task {
                        isSubmitting = true
                        let message = await store.joinHome(
                            code: code.uppercased(),
                            userName: name.trimmingCharacters(in: .whitespaces)
                        )
                        isSubmitting = false
                        if let message {
                            validationMessage = message
                        } else {
                            completion()
                        }
                    }
                }
            }
            .padding(.bottom, 18)
        }
        .padding(.horizontal, HomieMetric.screenPadding)
        .homieScreenBackground(.homieScreen)
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct CreateHomeFlowView: View {
    @EnvironmentObject private var store: AppStore
    @State private var step = 1
    @State private var roomCount = 2
    @State private var kitchen = "Кухня-гостиная"
    @State private var bathroom = "Отдельный"
    @State private var balcony = "Нет"
    @State private var bedrooms = 2
    @State private var homeName = "Наш домик"
    @State private var userName = "Макс"
    @State private var emails = ["lena7@gmail.com", ""]
    @State private var isSubmitting = false
    var completion: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("шаг \(step) из 3")
                .font(.subheadline.weight(.semibold))
                .frame(maxWidth: .infinity, alignment: .trailing)
                .padding(.top, 8)

            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    header
                    content
                }
                .padding(.top, 24)
                .padding(.bottom, 18)
            }
            .scrollIndicators(.hidden)

            PrimaryButton(
                title: isSubmitting ? "Создаём..." : step == 3 ? "Создать квартиру" : "Продолжить",
                isEnabled: canContinue && !isSubmitting
            ) {
                if step < 3 {
                    withAnimation { step += 1 }
                } else {
                    Task {
                        isSubmitting = true
                        await store.createHome(
                            name: homeName.trimmingCharacters(in: .whitespaces),
                            userName: userName.trimmingCharacters(in: .whitespaces),
                            emails: emails.filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
                        )
                        isSubmitting = false
                        completion()
                    }
                }
            }
            .padding(.vertical, 8)
        }
        .padding(.horizontal, HomieMetric.screenPadding)
        .homieScreenBackground(.homieScreen)
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var canContinue: Bool {
        step < 3 || (!homeName.trimmingCharacters(in: .whitespaces).isEmpty && !userName.trimmingCharacters(in: .whitespaces).isEmpty)
    }

    @ViewBuilder private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Создание квартиры")
                .font(.largeTitle.weight(.bold))
            Text(step == 1 ? "Сколько комнат в квартире?" : step == 2 ? "Укажи, какие помещения есть в квартире" : "Укажи email пользователя и отправь приглашение")
                .font(.title)
        }
    }

    @ViewBuilder private var content: some View {
        switch step {
        case 1:
            VStack(alignment: .leading, spacing: 12) {
                SectionLabel(title: "Количество комнат")
                HStack {
                    ForEach(1...5, id: \.self) { value in
                        HomieChip(title: "\(value)", selected: roomCount == value) { roomCount = value }
                    }
                }
            }
        case 2:
            VStack(alignment: .leading, spacing: 16) {
                ChoiceRow(title: "Кухня", choices: ["Отдельная", "Кухня-гостиная"], selected: $kitchen)
                ChoiceRow(title: "Санузел", choices: ["Отдельный", "Объединённый"], selected: $bathroom)
                ChoiceRow(title: "Балкон", choices: ["Нет", "Холодный", "Лоджия"], selected: $balcony)
                VStack(alignment: .leading, spacing: 8) {
                    SectionLabel(title: "Спальни")
                    FlowLayout {
                        ForEach(1...4, id: \.self) { value in
                            HomieChip(title: "\(value)", selected: bedrooms == value) { bedrooms = value }
                        }
                        HomieChip(title: "Другой вариант")
                    }
                }
            }
        default:
            VStack(alignment: .leading, spacing: 14) {
                LabeledOnboardingField(title: "Придумай название дома:", placeholder: "Наш домик", text: $homeName)
                LabeledOnboardingField(title: "Введи своё имя:", placeholder: "Макс", text: $userName)
                SectionLabel(title: "Введи email жильцов для приглашения:")
                ForEach(emails.indices, id: \.self) { index in
                    TextField("example@gmail.com", text: $emails[index])
                        .textInputAutocapitalization(.never)
                        .keyboardType(.emailAddress)
                        .padding(16)
                        .frame(height: 64)
                        .background(Color.homieSurface, in: RoundedRectangle(cornerRadius: HomieMetric.fieldRadius, style: .continuous))
                }
                VStack(alignment: .leading, spacing: 8) {
                    SectionLabel(title: "Код для входа:")
                    HStack {
                        Text("BREN8502").font(.title3.weight(.semibold))
                        Spacer()
                        Button("Скопировать") { UIPasteboard.general.string = "BREN8502" }
                            .foregroundStyle(.homieSecondary)
                    }
                    .padding(16)
                    .background(Color.homieSurface, in: RoundedRectangle(cornerRadius: HomieMetric.fieldRadius, style: .continuous))
                }
            }
        }
    }
}

private struct ChoiceRow: View {
    var title: String
    var choices: [String]
    @Binding var selected: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionLabel(title: title)
            FlowLayout {
                ForEach(choices, id: \.self) { choice in
                    HomieChip(title: choice, selected: selected == choice) { selected = choice }
                }
            }
        }
    }
}

private struct LabeledOnboardingField: View {
    var title: String
    var placeholder: String
    @Binding var text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionLabel(title: title)
            TextField(placeholder, text: $text)
                .padding(16)
                .frame(height: 64)
                .background(Color.homieSurface, in: RoundedRectangle(cornerRadius: HomieMetric.fieldRadius, style: .continuous))
        }
    }
}

