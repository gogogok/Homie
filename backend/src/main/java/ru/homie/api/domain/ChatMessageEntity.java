package ru.homie.api.domain;

import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

import java.time.Instant;
import java.util.UUID;

@Entity
@Table(name = "chat_messages")
public class ChatMessageEntity {
    @Id
    private UUID id;
    private UUID chatId;
    @Enumerated(EnumType.STRING)
    private MessageAuthor author;
    private String authorName;
    private String text;
    private Instant sentAt;
    private boolean delivered;

    protected ChatMessageEntity() {
    }

    public ChatMessageEntity(UUID id, UUID chatId, MessageAuthor author, String authorName,
                             String text, Instant sentAt, boolean delivered) {
        this.id = id;
        this.chatId = chatId;
        this.author = author;
        this.authorName = authorName;
        this.text = text;
        this.sentAt = sentAt;
        this.delivered = delivered;
    }

    public UUID getId() { return id; }
    public UUID getChatId() { return chatId; }
    public MessageAuthor getAuthor() { return author; }
    public String getAuthorName() { return authorName; }
    public String getText() { return text; }
    public Instant getSentAt() { return sentAt; }
    public boolean isDelivered() { return delivered; }
}

