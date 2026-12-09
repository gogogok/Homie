package ru.homie.api.controller;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;

import static org.hamcrest.Matchers.hasSize;
import static org.hamcrest.Matchers.greaterThanOrEqualTo;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.patch;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
class HomieApiIntegrationTest {
    @Autowired
    private MockMvc mockMvc;

    @Test
    void bootstrapContainsAllMainApplicationData() throws Exception {
        mockMvc.perform(get("/api/bootstrap"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.tasks", hasSize(greaterThanOrEqualTo(4))))
                .andExpect(jsonPath("$.chats", hasSize(4)))
                .andExpect(jsonPath("$.rooms", hasSize(5)))
                .andExpect(jsonPath("$.members", hasSize(3)));
    }

    @Test
    void taskCanBeCreatedAndCompleted() throws Exception {
        String body = """
                {
                  "id": "71000000-0000-0000-0000-000000000001",
                  "title": "Протереть пыль",
                  "category": "CLEANING",
                  "room": "Моя комната",
                  "deadline": "2030-05-10T18:30:00Z",
                  "details": "Протереть полки",
                  "assignee": "Макс",
                  "status": "PENDING",
                  "urgent": false,
                  "overdue": false
                }
                """;

        mockMvc.perform(post("/api/tasks")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(body))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.title").value("Протереть пыль"));

        mockMvc.perform(patch("/api/tasks/71000000-0000-0000-0000-000000000001/completion")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"completed\":true}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.status").value("COMPLETED"));
    }

    @Test
    void joinRejectsUnknownCode() throws Exception {
        mockMvc.perform(post("/api/households/join")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"code\":\"WRONG\",\"userName\":\"Макс\"}"))
                .andExpect(status().isBadRequest());
    }

    @Test
    void householdCanBeJoinedAndCreated() throws Exception {
        mockMvc.perform(post("/api/households/join")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"code\":\"BREN8502\",\"userName\":\"Даша\"}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.name").value("Наш домик"))
                .andExpect(jsonPath("$.userName").value("Даша"));

        mockMvc.perform(post("/api/households")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"name\":\"Квартира\",\"userName\":\"Даша\",\"emails\":[\"friend@example.com\"]}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.name").value("Квартира"))
                .andExpect(jsonPath("$.code").value("BREN8502"));
    }
}

