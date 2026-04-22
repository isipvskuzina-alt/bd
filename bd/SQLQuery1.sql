CREATE TABLE users (
    id INT IDENTITY(1,1) PRIMARY KEY,
    full_name NVARCHAR(100) NOT NULL,
    email NVARCHAR(100) NOT NULL UNIQUE,
    login NVARCHAR(50) NOT NULL UNIQUE,
    password NVARCHAR(255) NOT NULL,
    role NVARCHAR(20) NOT NULL CHECK (role IN ('student', 'master')),
    created_at DATETIME2 DEFAULT GETDATE()
);

INSERT INTO users (full_name, email, login, password, role) VALUES
(N'Сокка', N'sokka@watertribe.com', N'sokka', N'hash123', N'student'),
(N'Азула', N'azula@firenation.com', N'azula', N'hash123', N'student');

INSERT INTO users (full_name, email, login, password, role) VALUES
(N'Аанг', N'aang@airtemple.com', N'aang', N'hash123', N'master'),
(N'Зуко', N'zuko@firenation.com', N'zuko', N'hash123', N'master'),
(N'Катара', N'katara@watertribe.com', N'katara', N'hash123', N'master'),
(N'Тоф', N'toph@earthkingdom.com', N'toph', N'hash123', N'master');

CREATE TABLE elements (
    id INT IDENTITY(1,1) PRIMARY KEY,
    title NVARCHAR(50) NOT NULL,
    description NVARCHAR(MAX),
    master_id INT NULL,
    CONSTRAINT FK_elements_master FOREIGN KEY (master_id) REFERENCES users(id) ON DELETE SET NULL
);

INSERT INTO elements (title, description, master_id) VALUES
(N'Огонь', N'Стихия силы и страсти. Требует контроля эмоций.', (SELECT id FROM users WHERE login = N'zuko')),
(N'Вода', N'Стихия изменений и исцеления. Гибкость и адаптация.', (SELECT id FROM users WHERE login = N'katara')),
(N'Земля', N'Стихия стойкости. Непреклонность и защита.', (SELECT id FROM users WHERE login = N'toph')),
(N'Воздух', N'Стихия свободы. Скорость и уклонение.', (SELECT id FROM users WHERE login = N'aang'));


CREATE TABLE training_sessions (
    id INT IDENTITY(1,1) PRIMARY KEY,
    student_id INT NOT NULL,
    element_id INT NOT NULL,
    session_date DATE NOT NULL,
    session_time TIME NOT NULL,
    duration_minutes INT DEFAULT 60,
    status NVARCHAR(20) DEFAULT 'planned',
    CONSTRAINT FK_training_student FOREIGN KEY (student_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT FK_training_element FOREIGN KEY (element_id) REFERENCES elements(id) ON DELETE CASCADE,
    CONSTRAINT CHK_status CHECK (status IN ('planned', 'completed', 'cancelled'))
);

CREATE INDEX idx_training_student ON training_sessions(student_id);
CREATE INDEX idx_training_element ON training_sessions(element_id);
CREATE INDEX idx_training_date ON training_sessions(session_date);



INSERT INTO training_sessions (student_id, element_id, session_date, session_time, duration_minutes, status) VALUES
((SELECT id FROM users WHERE login = N'sokka'), (SELECT id FROM elements WHERE title = N'Вода'), '2026-05-01', '10:00:00', 60, N'planned'),
((SELECT id FROM users WHERE login = N'sokka'), (SELECT id FROM elements WHERE title = N'Земля'), '2026-05-02', '14:00:00', 90, N'planned'),
((SELECT id FROM users WHERE login = N'azula'), (SELECT id FROM elements WHERE title = N'Огонь'), '2026-05-01', '16:00:00', 60, N'planned');

SELECT 
    u_student.full_name AS student,
    e.title AS element,
    m.full_name AS master,
    ts.session_date,
    ts.session_time,
    ts.status
FROM training_sessions ts
INNER JOIN users u_student ON ts.student_id = u_student.id
INNER JOIN elements e ON ts.element_id = e.id
INNER JOIN users m ON e.master_id = m.id
ORDER BY ts.session_date, ts.session_time;

SELECT DISTINCT u.full_name AS student, e.title AS element
FROM training_sessions ts
JOIN users u ON ts.student_id = u.id
JOIN elements e ON ts.element_id = e.id
WHERE e.master_id = (SELECT id FROM users WHERE login = N'katara');

SELECT e.title, COUNT(ts.id) AS total_sessions
FROM elements e
LEFT JOIN training_sessions ts ON e.id = ts.element_id
GROUP BY e.title
ORDER BY total_sessions DESC;


