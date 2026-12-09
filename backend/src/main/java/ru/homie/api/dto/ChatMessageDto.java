package ru.homie.api.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import ru.homie.api.domain.MessageAuthor;

import java.time.Instant;
import java.util.UUID;

public record ChatMessageDto(
        UUID id,
        @NotNull UUID chatId,
        @NotNull MessageAuthor author,
        @NotBlank String authorName,
        @NotBlank String text,
        @NotNull Instant sentAt,
        boolean delivered
) {
}

