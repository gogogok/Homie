# Homie

Курсовой проект: нативное iOS-приложение для распределения домашних задач и Java backend.

## Структура

- `ios/Homie.xcodeproj` — SwiftUI-клиент (iOS 17+).
- `backend` — REST API на Java 17 + Spring Boot 3.3.

## Быстрый запуск

1. Backend:

   ```bash
   cd backend
   mvn spring-boot:run
   ```

   API будет доступен на `http://localhost:8080/api`. Для разработки используется H2, профиль `prod` настроен для PostgreSQL.

2. iOS:

   Откройте `ios/Homie.xcodeproj` в Xcode, выберите любой iPhone Simulator и запустите схему `Homie`.

Клиент сразу содержит локальные демо-данные и остаётся полностью рабочим без сервера. При доступном backend он синхронизирует задачи и сообщения. Код квартиры для сценария присоединения: `BREN8502`.

Адрес API по умолчанию — `http://127.0.0.1:8080/api`. Для запуска на физическом iPhone задайте в схеме Xcode переменную окружения `HOMIE_API_URL` с LAN-адресом Mac, например `http://192.168.1.10:8080/api`.

## Проверки

```bash
cd backend && mvn test
xcodebuild -project ios/Homie.xcodeproj -scheme Homie -sdk iphonesimulator -configuration Debug CODE_SIGNING_ALLOWED=NO build
```

## Архитектура

- SwiftUI + MVVM (`AppStore`) + `URLSession`.
- Локальный fallback через `UserDefaults`.
- Spring Boot + Spring Data JPA + Bean Validation.
- H2 для локального запуска, PostgreSQL для production-профиля.

Java сохранена осознанно: Spring Boot хорошо подходит для CRUD, валидации, WebSocket и PostgreSQL, а для этого проекта смена стека не дала бы заметного выигрыша. Kotlin сделал бы backend немного короче, но добавил бы ещё один язык без продуктовой необходимости.

