package ru.homie.api.service;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;
import ru.homie.api.domain.TaskEntity;
import ru.homie.api.dto.TaskDto;
import ru.homie.api.repository.TaskRepository;

import java.util.Comparator;
import java.util.List;
import java.util.UUID;

@Service
@Transactional
public class TaskService {
    private final TaskRepository repository;

    public TaskService(TaskRepository repository) {
        this.repository = repository;
    }

    @Transactional(readOnly = true)
    public List<TaskDto> findAll() {
        return repository.findAll().stream()
                .sorted(Comparator.comparingInt(TaskEntity::getDisplayOrder))
                .map(TaskService::toDto)
                .toList();
    }

    public TaskDto create(TaskDto input) {
        UUID id = input.id() == null ? UUID.randomUUID() : input.id();
        TaskEntity entity = new TaskEntity(
                id,
                input.title(),
                input.category(),
                input.room(),
                input.deadline(),
                input.details() == null ? "" : input.details(),
                input.assignee(),
                input.status(),
                input.urgent(),
                input.overdue(),
                (int) repository.count()
        );
        return toDto(repository.save(entity));
    }

    public TaskDto update(UUID id, TaskDto input) {
        TaskEntity entity = get(id);
        entity.replace(
                input.title(), input.category(), input.room(), input.deadline(),
                input.details() == null ? "" : input.details(), input.assignee(), input.status(),
                input.urgent(), input.overdue()
        );
        return toDto(repository.save(entity));
    }

    public TaskDto setCompleted(UUID id, boolean completed) {
        TaskEntity entity = get(id);
        entity.setCompleted(completed);
        return toDto(repository.save(entity));
    }

    private TaskEntity get(UUID id) {
        return repository.findById(id)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Задача не найдена"));
    }

    public static TaskDto toDto(TaskEntity entity) {
        return new TaskDto(
                entity.getId(), entity.getTitle(), entity.getCategory(), entity.getRoom(),
                entity.getDeadline(), entity.getDetails(), entity.getAssignee(), entity.getStatus(),
                entity.isUrgent(), entity.isOverdue()
        );
    }
}

