package ru.homie.api.dto;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;

import java.util.List;

public final class HouseholdDtos {
    private HouseholdDtos() {
    }

    public record JoinRequest(@NotBlank String code, @NotBlank String userName) {
    }

    public record CreateRequest(
            @NotBlank String name,
            @NotBlank String userName,
            List<@Email String> emails
    ) {
    }

    public record Response(String name, String code, String userName) {
    }
}

