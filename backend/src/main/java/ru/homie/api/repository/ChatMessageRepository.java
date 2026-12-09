package ru.homie.api.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import ru.homie.api.domain.ChatMessageEntity;

import java.util.List;
import java.util.UUID;

public interface ChatMessageRepository extends JpaRepository<ChatMessageEntity, UUID> {
    List<ChatMessageEntity> findAllByChatIdOrderBySentAt(UUID chatId);
}

