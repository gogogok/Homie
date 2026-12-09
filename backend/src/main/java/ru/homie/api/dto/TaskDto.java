package ru.homie.api.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import ru.homie.api.domain.TaskCategory;
import ru.homie.api.domain.TaskStatus;

import java.time.Instant;
import java.util.UUID;

public record TaskDto(
        UUID id,
        @NotBlank String title,
        @NotNull TaskCategory category,
        @NotBlank String room,
        @NotNull Instant deadline,
        String details,
        @NotBlank String assignee,
        @NotNull TaskStatus status,
        boolean urgent,
        boolean overdue
) {
}

