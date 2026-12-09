package ru.homie.api.service;

import org.springframework.stereotype.Service;
import ru.homie.api.dto.BootstrapDto;
import ru.homie.api.dto.ChatSummaryDto;
import ru.homie.api.dto.MemberDto;
import ru.homie.api.dto.RoomStatisticDto;

import java.util.List;
import java.util.UUID;

@Service
public class BootstrapService {
    public static final UUID HOME_CHAT_ID = UUID.fromString("11111111-1111-1111-1111-111111111111");
    public static final UUID HOMIE_CHAT_ID = UUID.fromString("22222222-2222-2222-2222-222222222222");
    public static final UUID VANYA_CHAT_ID = UUID.fromString("33333333-3333-3333-3333-333333333333");
    public static final UUID LENA_CHAT_ID = UUID.fromString("44444444-4444-4444-4444-444444444444");

    private final TaskService taskService;
    private final ChatService chatService;

    public BootstrapService(TaskService taskService, ChatService chatService) {
        this.taskService = taskService;
        this.chatService = chatService;
    }

    public BootstrapDto load() {
        return new BootstrapDto(taskService.findAll(), chats(), chatService.findAll(), rooms(), members());
    }

    public List<ChatSummaryDto> chats() {
        return List.of(
                new ChatSummaryDto(HOME_CHAT_ID, "Чат дома с Хоуми", "Предлагаю взять эту задачу Ване", "9:45", ChatSummaryDto.ChatKind.HOME, null),
                new ChatSummaryDto(HOMIE_CHAT_ID, "Хоуми", "Сначала пропылесось пол, потом возьми серую тряпку…", "9:41", ChatSummaryDto.ChatKind.HOMIE, null),
                new ChatSummaryDto(VANYA_CHAT_ID, "Ваня", "окей, отдыхай, но тогда завтра скину тебе…", "9:50", ChatSummaryDto.ChatKind.DIRECT, "Ваня"),
                new ChatSummaryDto(LENA_CHAT_ID, "Лена", "сорри, я на др сегодня", "10:15", ChatSummaryDto.ChatKind.DIRECT, "Лена")
        );
    }

    public List<RoomStatisticDto> rooms() {
        return List.of(
                new RoomStatisticDto(UUID.fromString("51000000-0000-0000-0000-000000000001"), "Общий", 79),
                new RoomStatisticDto(UUID.fromString("51000000-0000-0000-0000-000000000002"), "Кухня", 82),
                new RoomStatisticDto(UUID.fromString("51000000-0000-0000-0000-000000000003"), "Спальня", 50),
                new RoomStatisticDto(UUID.fromString("51000000-0000-0000-0000-000000000004"), "Туалет", 100),
                new RoomStatisticDto(UUID.fromString("51000000-0000-0000-0000-000000000005"), "Гостиная", 13)
        );
    }

    public List<MemberDto> members() {
        return List.of(
                new MemberDto(UUID.fromString("52000000-0000-0000-0000-000000000001"), "Я", 19),
                new MemberDto(UUID.fromString("52000000-0000-0000-0000-000000000002"), "Ваня", 37),
                new MemberDto(UUID.fromString("52000000-0000-0000-0000-000000000003"), "Лена", 44)
        );
    }
}

