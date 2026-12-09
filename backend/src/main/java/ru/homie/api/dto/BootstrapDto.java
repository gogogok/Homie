package ru.homie.api.dto;

import java.util.List;

public record BootstrapDto(
        List<TaskDto> tasks,
        List<ChatSummaryDto> chats,
        List<ChatMessageDto> messages,
        List<RoomStatisticDto> rooms,
        List<MemberDto> members
) {
}

