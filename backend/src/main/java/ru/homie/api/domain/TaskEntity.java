package ru.homie.api.domain;

import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

import java.time.Instant;
import java.util.UUID;

@Entity
@Table(name = "tasks")
public class TaskEntity {
    @Id
    private UUID id;
    private String title;
    @Enumerated(EnumType.STRING)
    private TaskCategory category;
    private String room;
    private Instant deadline;
    private String details;
    private String assignee;
    @Enumerated(EnumType.STRING)
    private TaskStatus status;
    private boolean urgent;
    private boolean overdue;
    private int displayOrder;

    protected TaskEntity() {
    }

    public TaskEntity(UUID id, String title, TaskCategory category, String room, Instant deadline,
                      String details, String assignee, TaskStatus status, boolean urgent, boolean overdue,
                      int displayOrder) {
        this.id = id;
        this.title = title;
        this.category = category;
        this.room = room;
        this.deadline = deadline;
        this.details = details;
        this.assignee = assignee;
        this.status = status;
        this.urgent = urgent;
        this.overdue = overdue;
        this.displayOrder = displayOrder;
    }

    public UUID getId() { return id; }
    public String getTitle() { return title; }
    public TaskCategory getCategory() { return category; }
    public String getRoom() { return room; }
    public Instant getDeadline() { return deadline; }
    public String getDetails() { return details; }
    public String getAssignee() { return assignee; }
    public TaskStatus getStatus() { return status; }
    public boolean isUrgent() { return urgent; }
    public boolean isOverdue() { return overdue; }
    public int getDisplayOrder() { return displayOrder; }

    public void replace(String title, TaskCategory category, String room, Instant deadline, String details,
                        String assignee, TaskStatus status, boolean urgent, boolean overdue) {
        this.title = title;
        this.category = category;
        this.room = room;
        this.deadline = deadline;
        this.details = details;
        this.assignee = assignee;
        this.status = status;
        this.urgent = urgent;
        this.overdue = overdue;
    }

    public void setCompleted(boolean completed) {
        status = completed ? TaskStatus.COMPLETED : TaskStatus.PENDING;
    }
}

