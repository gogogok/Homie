package ru.homie.api.controller;

import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.messaging.simp.SimpMessagingTemplate;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import ru.homie.api.dto.ChatMessageDto;
import ru.homie.api.service.ChatService;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/chats")
public class ChatController {
    private final ChatService service;
    private final SimpMessagingTemplate messaging;

    public ChatController(ChatService service, SimpMessagingTemplate messaging) {
        this.service = service;
        this.messaging = messaging;
    }

    @GetMapping("/{chatId}/messages")
    public List<ChatMessageDto> messages(@PathVariable UUID chatId) {
        return service.findByChat(chatId);
    }

    @PostMapping("/{chatId}/messages")
    @ResponseStatus(HttpStatus.CREATED)
    public ChatMessageDto send(@PathVariable UUID chatId, @Valid @RequestBody ChatMessageDto input) {
        ChatMessageDto saved = service.create(chatId, input);
        messaging.convertAndSend("/topic/chats/" + chatId, saved);
        return saved;
    }
}

