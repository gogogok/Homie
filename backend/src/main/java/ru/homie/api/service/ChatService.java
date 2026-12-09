package ru.homie.api.service;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import ru.homie.api.domain.ChatMessageEntity;
import ru.homie.api.dto.ChatMessageDto;
import ru.homie.api.repository.ChatMessageRepository;

import java.util.Comparator;
import java.util.List;
import java.util.UUID;

@Service
@Transactional
public class ChatService {
    private final ChatMessageRepository repository;

    public ChatService(ChatMessageRepository repository) {
        this.repository = repository;
    }

    @Transactional(readOnly = true)
    public List<ChatMessageDto> findAll() {
        return repository.findAll().stream()
                .sorted(Comparator.comparing(ChatMessageEntity::getSentAt))
                .map(ChatService::toDto)
                .toList();
    }

    @Transactional(readOnly = true)
    public List<ChatMessageDto> findByChat(UUID chatId) {
        return repository.findAllByChatIdOrderBySentAt(chatId).stream()
                .map(ChatService::toDto)
                .toList();
    }

    public ChatMessageDto create(UUID chatId, ChatMessageDto input) {
        ChatMessageEntity entity = new ChatMessageEntity(
                input.id() == null ? UUID.randomUUID() : input.id(),
                chatId,
                input.author(),
                input.authorName(),
                input.text(),
                input.sentAt(),
                true
        );
        return toDto(repository.save(entity));
    }

    public static ChatMessageDto toDto(ChatMessageEntity entity) {
        return new ChatMessageDto(
                entity.getId(), entity.getChatId(), entity.getAuthor(), entity.getAuthorName(),
                entity.getText(), entity.getSentAt(), entity.isDelivered()
        );
    }
}

