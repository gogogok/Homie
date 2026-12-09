package ru.homie.api.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import ru.homie.api.domain.TaskEntity;

import java.util.UUID;

public interface TaskRepository extends JpaRepository<TaskEntity, UUID> {
}

