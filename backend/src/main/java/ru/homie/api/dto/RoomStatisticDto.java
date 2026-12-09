package ru.homie.api.dto;

import java.util.UUID;

public record RoomStatisticDto(UUID id, String name, int cleanliness) {
}

