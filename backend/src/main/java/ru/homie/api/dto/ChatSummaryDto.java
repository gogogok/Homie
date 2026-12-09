package ru.homie.api.dto;

import java.util.UUID;

public record ChatSummaryDto(
        UUID id,
        String title,
        String preview,
        String time,
        ChatKind kind,
        String personName
) {
    public enum ChatKind { HOME, HOMIE, DIRECT }
}

