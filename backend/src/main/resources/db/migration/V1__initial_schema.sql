CREATE TABLE tasks (
    id UUID PRIMARY KEY,
    title VARCHAR(255),
    category VARCHAR(255),
    room VARCHAR(255),
    deadline TIMESTAMP WITH TIME ZONE,
    details VARCHAR(255),
    assignee VARCHAR(255),
    status VARCHAR(255),
    urgent BOOLEAN NOT NULL,
    overdue BOOLEAN NOT NULL,
    display_order INTEGER NOT NULL,

    CONSTRAINT chk_task_category CHECK (
        category IN (
            'CLEANING', 'SHOPPING', 'PLANTS',
            'LAUNDRY', 'BATHROOM', 'HOME'
        )
    ),

    CONSTRAINT chk_task_status CHECK (
        status IN ('PENDING', 'COMPLETED', 'PROPOSED')
    )
);

CREATE TABLE chat_messages (
    id UUID PRIMARY KEY,
    chat_id UUID,
    author VARCHAR(255),
    author_name VARCHAR(255),
    text VARCHAR(255),
    sent_at TIMESTAMP WITH TIME ZONE,
    delivered BOOLEAN NOT NULL,

    CONSTRAINT chk_message_author CHECK (
        author IN ('ME', 'HOMIE', 'MEMBER')
    )
);

CREATE INDEX idx_chat_messages_chat_id_sent_at
    ON chat_messages (chat_id, sent_at);

