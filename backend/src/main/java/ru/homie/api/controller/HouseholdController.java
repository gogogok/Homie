package ru.homie.api.controller;

import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.server.ResponseStatusException;
import ru.homie.api.dto.HouseholdDtos;

@RestController
@RequestMapping("/api/households")
public class HouseholdController {
    private static final String DEMO_CODE = "BREN8502";

    @PostMapping("/join")
    public HouseholdDtos.Response join(@Valid @RequestBody HouseholdDtos.JoinRequest request) {
        if (!DEMO_CODE.equalsIgnoreCase(request.code())) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Код квартиры не найден");
        }
        return new HouseholdDtos.Response("Наш домик", DEMO_CODE, request.userName());
    }

    @PostMapping
    public HouseholdDtos.Response create(@Valid @RequestBody HouseholdDtos.CreateRequest request) {
        return new HouseholdDtos.Response(request.name(), DEMO_CODE, request.userName());
    }
}

