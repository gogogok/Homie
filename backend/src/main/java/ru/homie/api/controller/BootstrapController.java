package ru.homie.api.controller;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import ru.homie.api.dto.BootstrapDto;
import ru.homie.api.service.BootstrapService;

@RestController
@RequestMapping("/api/bootstrap")
public class BootstrapController {
    private final BootstrapService service;

    public BootstrapController(BootstrapService service) {
        this.service = service;
    }

    @GetMapping
    public BootstrapDto load() {
        return service.load();
    }
}

