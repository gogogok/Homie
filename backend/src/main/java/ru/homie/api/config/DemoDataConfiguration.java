package ru.homie.api.config;

import org.springframework.boot.CommandLineRunner;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import ru.homie.api.domain.ChatMessageEntity;
import ru.homie.api.domain.MessageAuthor;
import ru.homie.api.domain.TaskCategory;
import ru.homie.api.domain.TaskEntity;
import ru.homie.api.domain.TaskStatus;
import ru.homie.api.repository.ChatMessageRepository;
import ru.homie.api.repository.TaskRepository;
import ru.homie.api.service.BootstrapService;
import org.springframework.context.annotation.Profile;

import java.time.Instant;
import java.time.ZoneId;
import java.time.ZonedDateTime;
import java.util.List;
import java.util.UUID;

@Configuration
@Profile({"default", "local"})
public class DemoDataConfiguration {
    @Bean
    CommandLineRunner demoData(TaskRepository tasks, ChatMessageRepository messages) {
        return args -> {
            if (tasks.count() == 0) {
                ZonedDateTime now = ZonedDateTime.now(ZoneId.systemDefault());
                tasks.saveAll(List.of(
                        task("61000000-0000-0000-0000-000000000001", "Помыть посуду", TaskCategory.CLEANING, "Кухня-гостиная", now.withHour(14).withMinute(0), "Помыть посуду после обеда", true, false, 0),
                        task("61000000-0000-0000-0000-000000000002", "Купить продукты", TaskCategory.SHOPPING, "По дому", now.withHour(22).withMinute(0), "Нужно купить продукты на неделю: молоко, яйца, овощи и крупы", false, false, 1),
                        task("61000000-0000-0000-0000-000000000003", "Вынести мусор", TaskCategory.HOME, "Кухня-гостиная", now.minusDays(1).withHour(21).withMinute(0), "Забрать пакеты из кухни", true, true, 2),
                        task("61000000-0000-0000-0000-000000000004", "Полить цветы", TaskCategory.PLANTS, "Моя комната", now.withHour(20).withMinute(0), "Полить все растения у окна", false, false, 3)
                ));
            }

            if (messages.count() == 0) {
                Instant now = Instant.now();
                messages.saveAll(List.of(
                        message("62000000-0000-0000-0000-000000000001", BootstrapService.HOME_CHAT_ID, MessageAuthor.HOMIE, "Хоуми", "Ребята, у вас 5 задач на сегодня. Всё успеваете?", now.minusSeconds(300)),
                        message("62000000-0000-0000-0000-000000000002", BootstrapService.HOMIE_CHAT_ID, MessageAuthor.HOMIE, "Хоуми", "Привет! С чем я могу тебе помочь?", now.minusSeconds(120)),
                        message("62000000-0000-0000-0000-000000000003", BootstrapService.HOMIE_CHAT_ID, MessageAuthor.ME, "Макс", "Мне передали задачу помыть пол, а я не понимаю, какую тряпку брать и что делать с PetWash", now.minusSeconds(60)),
                        message("62000000-0000-0000-0000-000000000004", BootstrapService.HOMIE_CHAT_ID, MessageAuthor.HOMIE, "Хоуми", "Сначала пропылесось пол, потом возьми серую тряпку из ванной. Добавь 1 колпачок PetWash в ведро с тёплой водой 👌", now)
                ));
            }
        };
    }

    private static TaskEntity task(String id, String title, TaskCategory category, String room,
                                   ZonedDateTime deadline, String details, boolean urgent, boolean overdue,
                                   int displayOrder) {
        return new TaskEntity(UUID.fromString(id), title, category, room, deadline.toInstant(), details,
                "Макс", TaskStatus.PENDING, urgent, overdue, displayOrder);
    }

    private static ChatMessageEntity message(String id, UUID chatId, MessageAuthor author,
                                             String authorName, String text, Instant sentAt) {
        return new ChatMessageEntity(UUID.fromString(id), chatId, author, authorName, text, sentAt, true);
    }
}

