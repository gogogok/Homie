package ru.homie.api.dto;

import java.util.UUID;

public record MemberDto(UUID id, String name, int contribution) {
}

