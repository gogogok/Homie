package ru.homie.api.controller;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import ru.homie.api.dto.MemberDto;
import ru.homie.api.dto.RoomStatisticDto;
import ru.homie.api.service.BootstrapService;

import java.util.List;

@RestController
@RequestMapping("/api/statistics")
public class StatisticsController {
    private final BootstrapService service;

    public StatisticsController(BootstrapService service) {
        this.service = service;
    }

    @GetMapping("/rooms")
    public List<RoomStatisticDto> rooms() {
        return service.rooms();
    }

    @GetMapping("/members")
    public List<MemberDto> members() {
        return service.members();
    }
}

