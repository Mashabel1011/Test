-- ЗАДАНИЕ: Графовые базы в MS SQL Server
-- ВАРИАНТ 39: Форум (Темы, ответы, модераторы)

USE master
GO

-- Закрываем все соединения к нашей базе
IF EXISTS (SELECT 1 FROM sys.databases WHERE name = 'ForumGraphDB')
BEGIN
    ALTER DATABASE ForumGraphDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
END
GO

-- Удаляем старую базу, если существует
DROP DATABASE IF EXISTS ForumGraphDB;
GO

-- Создаем новую базу данных
CREATE DATABASE ForumGraphDB;
GO

USE ForumGraphDB;
GO

-- 1. СОЗДАНИЕ ТАБЛИЦ УЗЛОВ (NODES)

-- Таблица 1: Пользователи (обычные участники форума)
CREATE TABLE Users (
    UserID INT PRIMARY KEY,
    UserName NVARCHAR(100) NOT NULL,
    Email NVARCHAR(100) NOT NULL,
    RegistrationDate DATETIME NOT NULL
) AS NODE;
GO

-- Таблица 2: Темы (обсуждения на форуме)
CREATE TABLE Topics (
    TopicID INT PRIMARY KEY,
    Title NVARCHAR(200) NOT NULL,
    CreatedDate DATETIME NOT NULL,
    ViewsCount INT DEFAULT 0
) AS NODE;
GO

-- Таблица 3: Ответы (сообщения в темах)
CREATE TABLE Replies (
    ReplyID INT PRIMARY KEY,
    Content NVARCHAR(MAX) NOT NULL,
    PostDate DATETIME NOT NULL,
    LikeCount INT DEFAULT 0
) AS NODE;
GO

-- Таблица 4: Модераторы (специальные пользователи с правами)
CREATE TABLE Moderators (
    ModeratorID INT PRIMARY KEY,
    UserName NVARCHAR(100) NOT NULL,
    Email NVARCHAR(100) NOT NULL,
    PermissionsLevel INT NOT NULL, -- 1=Junior, 2=Senior, 3=Admin
    HireDate DATETIME NOT NULL
) AS NODE;
GO

-- 2. СОЗДАНИЕ ТАБЛИЦ РЕБЕР (EDGES) С ОГРАНИЧЕНИЯМИ

-- Ребро 1: Пользователь создает тему
CREATE TABLE UserCreatesTopic (
    CreateDate DATETIME NOT NULL,
    IPAddress NVARCHAR(45) NULL
) AS EDGE;
GO

ALTER TABLE UserCreatesTopic ADD CONSTRAINT EC_UserCreatesTopic 
    CONNECTION (Users TO Topics);
GO

-- Ребро 2: Пользователь пишет ответ
CREATE TABLE UserWritesReply (
    WriteDate DATETIME NOT NULL,
    EditedDate DATETIME NULL,
    IsEdited BIT DEFAULT 0
) AS EDGE;
GO

ALTER TABLE UserWritesReply ADD CONSTRAINT EC_UserWritesReply 
    CONNECTION (Users TO Replies);
GO

-- Ребро 3: Ответ принадлежит теме
CREATE TABLE ReplyBelongsTopic (
    Status NVARCHAR(20) DEFAULT 'Published'
) AS EDGE;
GO

ALTER TABLE ReplyBelongsTopic ADD CONSTRAINT EC_ReplyBelongsTopic 
    CONNECTION (Replies TO Topics);
GO

-- Ребро 4: Модератор управляет темой
CREATE TABLE ModeratorControlsTopic (
    ControlDate DATETIME NOT NULL,
    ActionTaken NVARCHAR(50) NOT NULL,
    Reason NVARCHAR(200) NULL
) AS EDGE;
GO

ALTER TABLE ModeratorControlsTopic ADD CONSTRAINT EC_ModeratorControlsTopic 
    CONNECTION (Moderators TO Topics);
GO

-- Ребро 5: Ответ является ответом на другой ответ
CREATE TABLE ReplyToReply (
    RelationType NVARCHAR(20) DEFAULT 'Answer',
    DepthLevel INT DEFAULT 1
) AS EDGE;
GO

ALTER TABLE ReplyToReply ADD CONSTRAINT EC_ReplyToReply 
    CONNECTION (Replies TO Replies);
GO

-- 3. ЗАПОЛНЕНИЕ ТАБЛИЦ УЗЛОВ (10+ записей в каждую таблицу)

-- Заполнение Users (10 пользователей) - используем безопасный формат даты
INSERT INTO Users (UserID, UserName, Email, RegistrationDate) VALUES
(1, 'Alex', 'alex@example.com', '20240115 10:00:00'),
(2, 'Maria', 'maria@example.com', '20240220 14:30:00'),
(3, 'John', 'john@example.com', '20240310 09:15:00'),
(4, 'Elena', 'elena@example.com', '20240405 16:45:00'),
(5, 'Dmitry', 'dmitry@example.com', '20240512 11:20:00'),
(6, 'Anna', 'anna@example.com', '20240618 13:10:00'),
(7, 'Sergey', 'sergey@example.com', '20240722 08:55:00'),
(8, 'Olga', 'olga@example.com', '20240830 17:40:00'),
(9, 'Pavel', 'pavel@example.com', '20240914 12:05:00'),
(10, 'Natalia', 'natalia@example.com', '20241001 19:25:00');
GO

-- Заполнение Topics (10 тем)
INSERT INTO Topics (TopicID, Title, CreatedDate, ViewsCount) VALUES
(1, 'SQL Server Graph Databases', '20250101 09:00:00', 1540),
(2, 'Java Multithreading Best Practices', '20250102 10:15:00', 2340),
(3, 'Python vs Java: Which is Better?', '20250103 11:30:00', 3210),
(4, 'Getting Started with Docker', '20250104 13:45:00', 890),
(5, 'React Hooks Explained', '20250105 14:20:00', 2100),
(6, 'Machine Learning Basics', '20250106 15:10:00', 1870),
(7, 'Cloud Computing AWS vs Azure', '20250107 16:35:00', 1430),
(8, 'Cybersecurity Tips 2025', '20250108 09:50:00', 980),
(9, 'DevOps CI/CD Pipelines', '20250109 11:25:00', 1670),
(10, 'Database Indexing Strategies', '20250110 14:00:00', 1240);
GO

-- Заполнение Replies (15 ответов)
INSERT INTO Replies (ReplyID, Content, PostDate, LikeCount) VALUES
(1, 'Great article! Thanks for sharing.', '20250110 09:30:00', 12),
(2, 'I have a question about indexes...', '20250110 10:15:00', 3),
(3, 'This helped me a lot!', '20250111 14:20:00', 8),
(4, 'Can you provide more examples?', '20250112 11:45:00', 2),
(5, 'I disagree with this approach.', '20250113 08:00:00', 15),
(6, 'What about performance considerations?', '20250113 16:30:00', 5),
(7, 'Thanks for the detailed explanation!', '20250114 09:15:00', 7),
(8, 'This is exactly what I needed.', '20250115 12:40:00', 4),
(9, 'I recommend using Python instead.', '20250116 10:00:00', 22),
(10, 'Great comparison table!', '20250117 15:20:00', 11),
(11, 'How do I install Docker on Windows?', '20250118 08:45:00', 1),
(12, 'Check the official documentation.', '20250119 13:10:00', 6),
(13, 'This is a common pitfall.', '20250120 11:30:00', 9),
(14, 'I had the same issue last week.', '20250121 09:50:00', 3),
(15, 'Thanks for the solution!', '20250122 17:15:00', 14);
GO

-- Заполнение Moderators (5 модераторов)
INSERT INTO Moderators (ModeratorID, UserName, Email, PermissionsLevel, HireDate) VALUES
(1, 'ModeratorMike', 'mike@forum.com', 2, '20240110 09:00:00'),
(2, 'ModeratorJane', 'jane@forum.com', 3, '20240215 10:30:00'),
(3, 'ModeratorTom', 'tom@forum.com', 1, '20240320 14:15:00'),
(4, 'ModeratorLisa', 'lisa@forum.com', 2, '20240425 11:45:00'),
(5, 'AdminKate', 'kate@forum.com', 3, '20240105 08:00:00');
GO


-- 4. ЗАПОЛНЕНИЕ ТАБЛИЦ РЕБЕР (СВЯЗЕЙ)

PRINT '=== Вставка связей UserCreatesTopic ===';
-- 4.1 Пользователи создают темы (UserCreatesTopic)
INSERT INTO UserCreatesTopic ($from_id, $to_id, CreateDate, IPAddress)
SELECT 
    u.$node_id,
    t.$node_id,
    '20250101 09:00:00',
    '192.168.1.1'
FROM Users u, Topics t
WHERE u.UserID = 1 AND t.TopicID = 1
UNION ALL
SELECT u.$node_id, t.$node_id, '20250102 10:15:00', '192.168.1.2'
FROM Users u, Topics t WHERE u.UserID = 2 AND t.TopicID = 2
UNION ALL
SELECT u.$node_id, t.$node_id, '20250103 11:30:00', '192.168.1.3'
FROM Users u, Topics t WHERE u.UserID = 3 AND t.TopicID = 3
UNION ALL
SELECT u.$node_id, t.$node_id, '20250104 13:45:00', '192.168.1.4'
FROM Users u, Topics t WHERE u.UserID = 4 AND t.TopicID = 4
UNION ALL
SELECT u.$node_id, t.$node_id, '20250105 14:20:00', '192.168.1.5'
FROM Users u, Topics t WHERE u.UserID = 5 AND t.TopicID = 5
UNION ALL
SELECT u.$node_id, t.$node_id, '20250106 15:10:00', '192.168.1.6'
FROM Users u, Topics t WHERE u.UserID = 6 AND t.TopicID = 6
UNION ALL
SELECT u.$node_id, t.$node_id, '20250107 16:35:00', '192.168.1.7'
FROM Users u, Topics t WHERE u.UserID = 7 AND t.TopicID = 7
UNION ALL
SELECT u.$node_id, t.$node_id, '20250108 09:50:00', '192.168.1.8'
FROM Users u, Topics t WHERE u.UserID = 8 AND t.TopicID = 8
UNION ALL
SELECT u.$node_id, t.$node_id, '20250109 11:25:00', '192.168.1.9'
FROM Users u, Topics t WHERE u.UserID = 9 AND t.TopicID = 9
UNION ALL
SELECT u.$node_id, t.$node_id, '20250110 14:00:00', '192.168.1.10'
FROM Users u, Topics t WHERE u.UserID = 10 AND t.TopicID = 10;
GO

PRINT '=== Вставка связей UserWritesReply ===';
-- 4.2 Пользователи пишут ответы (UserWritesReply)
INSERT INTO UserWritesReply ($from_id, $to_id, WriteDate, EditedDate, IsEdited)
SELECT u.$node_id, r.$node_id, '20250110 09:30:00', NULL, 0
FROM Users u, Replies r WHERE u.UserID = 2 AND r.ReplyID = 1
UNION ALL
SELECT u.$node_id, r.$node_id, '20250110 10:15:00', '20250111 08:00:00', 1
FROM Users u, Replies r WHERE u.UserID = 3 AND r.ReplyID = 2
UNION ALL
SELECT u.$node_id, r.$node_id, '20250111 14:20:00', NULL, 0
FROM Users u, Replies r WHERE u.UserID = 4 AND r.ReplyID = 3
UNION ALL
SELECT u.$node_id, r.$node_id, '20250112 11:45:00', NULL, 0
FROM Users u, Replies r WHERE u.UserID = 5 AND r.ReplyID = 4
UNION ALL
SELECT u.$node_id, r.$node_id, '20250113 08:00:00', '20250113 09:00:00', 1
FROM Users u, Replies r WHERE u.UserID = 1 AND r.ReplyID = 5
UNION ALL
SELECT u.$node_id, r.$node_id, '20250113 16:30:00', NULL, 0
FROM Users u, Replies r WHERE u.UserID = 6 AND r.ReplyID = 6
UNION ALL
SELECT u.$node_id, r.$node_id, '20250114 09:15:00', NULL, 0
FROM Users u, Replies r WHERE u.UserID = 7 AND r.ReplyID = 7
UNION ALL
SELECT u.$node_id, r.$node_id, '20250115 12:40:00', NULL, 0
FROM Users u, Replies r WHERE u.UserID = 8 AND r.ReplyID = 8
UNION ALL
SELECT u.$node_id, r.$node_id, '20250116 10:00:00', NULL, 0
FROM Users u, Replies r WHERE u.UserID = 3 AND r.ReplyID = 9
UNION ALL
SELECT u.$node_id, r.$node_id, '20250117 15:20:00', NULL, 0
FROM Users u, Replies r WHERE u.UserID = 9 AND r.ReplyID = 10
UNION ALL
SELECT u.$node_id, r.$node_id, '20250118 08:45:00', NULL, 0
FROM Users u, Replies r WHERE u.UserID = 10 AND r.ReplyID = 11
UNION ALL
SELECT u.$node_id, r.$node_id, '20250119 13:10:00', NULL, 0
FROM Users u, Replies r WHERE u.UserID = 1 AND r.ReplyID = 12
UNION ALL
SELECT u.$node_id, r.$node_id, '20250120 11:30:00', '20250120 14:00:00', 1
FROM Users u, Replies r WHERE u.UserID = 4 AND r.ReplyID = 13
UNION ALL
SELECT u.$node_id, r.$node_id, '20250121 09:50:00', NULL, 0
FROM Users u, Replies r WHERE u.UserID = 5 AND r.ReplyID = 14
UNION ALL
SELECT u.$node_id, r.$node_id, '20250122 17:15:00', NULL, 0
FROM Users u, Replies r WHERE u.UserID = 6 AND r.ReplyID = 15;
GO

PRINT '=== Вставка связей ReplyBelongsTopic ===';
-- 4.3 Ответы принадлежат темам (ReplyBelongsTopic)
INSERT INTO ReplyBelongsTopic ($from_id, $to_id, Status)
SELECT r.$node_id, t.$node_id, 'Published'
FROM Replies r, Topics t WHERE r.ReplyID = 1 AND t.TopicID = 1
UNION ALL
SELECT r.$node_id, t.$node_id, 'Published'
FROM Replies r, Topics t WHERE r.ReplyID = 2 AND t.TopicID = 1
UNION ALL
SELECT r.$node_id, t.$node_id, 'Published'
FROM Replies r, Topics t WHERE r.ReplyID = 3 AND t.TopicID = 2
UNION ALL
SELECT r.$node_id, t.$node_id, 'Published'
FROM Replies r, Topics t WHERE r.ReplyID = 4 AND t.TopicID = 2
UNION ALL
SELECT r.$node_id, t.$node_id, 'Published'
FROM Replies r, Topics t WHERE r.ReplyID = 5 AND t.TopicID = 3
UNION ALL
SELECT r.$node_id, t.$node_id, 'Published'
FROM Replies r, Topics t WHERE r.ReplyID = 6 AND t.TopicID = 3
UNION ALL
SELECT r.$node_id, t.$node_id, 'Published'
FROM Replies r, Topics t WHERE r.ReplyID = 7 AND t.TopicID = 4
UNION ALL
SELECT r.$node_id, t.$node_id, 'Published'
FROM Replies r, Topics t WHERE r.ReplyID = 8 AND t.TopicID = 4
UNION ALL
SELECT r.$node_id, t.$node_id, 'Published'
FROM Replies r, Topics t WHERE r.ReplyID = 9 AND t.TopicID = 4
UNION ALL
SELECT r.$node_id, t.$node_id, 'Published'
FROM Replies r, Topics t WHERE r.ReplyID = 10 AND t.TopicID = 5
UNION ALL
SELECT r.$node_id, t.$node_id, 'Published'
FROM Replies r, Topics t WHERE r.ReplyID = 11 AND t.TopicID = 4
UNION ALL
SELECT r.$node_id, t.$node_id, 'Published'
FROM Replies r, Topics t WHERE r.ReplyID = 12 AND t.TopicID = 5
UNION ALL
SELECT r.$node_id, t.$node_id, 'Published'
FROM Replies r, Topics t WHERE r.ReplyID = 13 AND t.TopicID = 6
UNION ALL
SELECT r.$node_id, t.$node_id, 'Published'
FROM Replies r, Topics t WHERE r.ReplyID = 14 AND t.TopicID = 6
UNION ALL
SELECT r.$node_id, t.$node_id, 'Published'
FROM Replies r, Topics t WHERE r.ReplyID = 15 AND t.TopicID = 7;
GO

PRINT '=== Вставка связей ModeratorControlsTopic ===';
-- 4.4 Модераторы управляют темами (ModeratorControlsTopic)
INSERT INTO ModeratorControlsTopic ($from_id, $to_id, ControlDate, ActionTaken, Reason)
SELECT m.$node_id, t.$node_id, '20250115 10:00:00', 'Pinned', 'Important topic about SQL Server'
FROM Moderators m, Topics t WHERE m.ModeratorID = 1 AND t.TopicID = 1
UNION ALL
SELECT m.$node_id, t.$node_id, '20250120 14:30:00', 'Closed', 'Discussion ended'
FROM Moderators m, Topics t WHERE m.ModeratorID = 2 AND t.TopicID = 2
UNION ALL
SELECT m.$node_id, t.$node_id, '20250125 09:15:00', 'Pinned', 'Useful for beginners'
FROM Moderators m, Topics t WHERE m.ModeratorID = 3 AND t.TopicID = 5
UNION ALL
SELECT m.$node_id, t.$node_id, '20250130 11:00:00', 'Deleted', 'Spam content'
FROM Moderators m, Topics t WHERE m.ModeratorID = 4 AND t.TopicID = 8
UNION ALL
SELECT m.$node_id, t.$node_id, '20250201 16:20:00', 'Moved', 'Moved to Programming section'
FROM Moderators m, Topics t WHERE m.ModeratorID = 5 AND t.TopicID = 3;
GO

PRINT '=== Вставка связей ReplyToReply ===';
-- 4.5 Иерархия ответов (ReplyToReply)
INSERT INTO ReplyToReply ($from_id, $to_id, RelationType, DepthLevel)
SELECT r1.$node_id, r2.$node_id, 'Answer', 1
FROM Replies r1, Replies r2 WHERE r1.ReplyID = 1 AND r2.ReplyID = 2
UNION ALL
SELECT r1.$node_id, r2.$node_id, 'Answer', 2
FROM Replies r1, Replies r2 WHERE r1.ReplyID = 2 AND r2.ReplyID = 3
UNION ALL
SELECT r1.$node_id, r2.$node_id, 'Answer', 1
FROM Replies r1, Replies r2 WHERE r1.ReplyID = 5 AND r2.ReplyID = 6
UNION ALL
SELECT r1.$node_id, r2.$node_id, 'Quote', 2
FROM Replies r1, Replies r2 WHERE r1.ReplyID = 6 AND r2.ReplyID = 9
UNION ALL
SELECT r1.$node_id, r2.$node_id, 'Answer', 1
FROM Replies r1, Replies r2 WHERE r1.ReplyID = 7 AND r2.ReplyID = 11
UNION ALL
SELECT r1.$node_id, r2.$node_id, 'Answer', 2
FROM Replies r1, Replies r2 WHERE r1.ReplyID = 11 AND r2.ReplyID = 8
UNION ALL
SELECT r1.$node_id, r2.$node_id, 'Answer', 1
FROM Replies r1, Replies r2 WHERE r1.ReplyID = 10 AND r2.ReplyID = 12;
GO

-- 5. ЗАПРОСЫ С ИСПОЛЬЗОВАНИЕМ MATCH (5 запросов)


-- Запрос 1: Найти все темы, созданные пользователем 'Alex'
PRINT '=== Запрос 1: Темы, созданные Alex ===';
SELECT 
    u.UserName,
    t.Title AS TopicTitle,
    ct.CreateDate
FROM Users u, UserCreatesTopic ct, Topics t
WHERE MATCH(u-(ct)->t)
    AND u.UserName = 'Alex';
GO

-- Запрос 2: Цепочка из 3 узлов - найти ответы пользователя Maria в темах, созданных John
PRINT '=== Запрос 2: Ответы Maria в темах John ===';
SELECT 
    u_from.UserName AS Author,
    LEFT(r.Content, 50) AS ReplyPreview,
    t.Title AS TopicTitle,
    u_to.UserName AS TopicOwner
FROM Users u_from, UserWritesReply wr, Replies r, ReplyBelongsTopic bt, Topics t, UserCreatesTopic ct, Users u_to
WHERE MATCH(u_from-(wr)->r-(bt)->t-(ct)->u_to)
    AND u_from.UserName = 'Maria'
    AND u_to.UserName = 'John';
GO

-- Запрос 3: Найти все ответы в теме 'SQL Server Graph Databases' с указанием автора
PRINT '=== Запрос 3: Ответы в SQL Server теме ===';
SELECT 
    t.Title AS TopicTitle,
    u.UserName AS Author,
    LEFT(r.Content, 50) AS ReplyPreview,
    r.PostDate
FROM Topics t, ReplyBelongsTopic bt, Replies r, UserWritesReply wr, Users u
WHERE MATCH(t<-(bt)-r-(wr)->u)
    AND t.Title = 'SQL Server Graph Databases'
ORDER BY r.PostDate;
GO

-- Запрос 4: Найти все темы, которыми управлял модератор 'ModeratorJane'
PRINT '=== Запрос 4: Темы, управляемые ModeratorJane ===';
SELECT 
    m.UserName AS Moderator,
    t.Title AS TopicTitle,
    mct.ActionTaken,
    mct.ControlDate,
    mct.Reason
FROM Moderators m, ModeratorControlsTopic mct, Topics t
WHERE MATCH(m-(mct)->t)
    AND m.UserName = 'ModeratorJane';
GO

-- Запрос 5: Найти иерархию ответов (цепочку обсуждения) для ветки, начинающейся с ответа 1
PRINT '=== Запрос 5: Иерархия ответов от ReplyID=1 ===';
SELECT 
    r1.ReplyID AS ParentReplyID,
    LEFT(r1.Content, 50) AS ParentContent,
    r2.ReplyID AS ChildReplyID,
    LEFT(r2.Content, 50) AS ChildContent,
    rtr.RelationType,
    rtr.DepthLevel
FROM Replies r1, ReplyToReply rtr, Replies r2
WHERE MATCH(r1-(rtr)->r2)
    AND r1.ReplyID = 1;
GO

-- 6. ЗАПРОСЫ С ИСПОЛЬЗОВАНИЕМ SHORTEST_PATH (2 запроса)

-- Запрос 6: Найти кратчайший путь ответов от ReplyID=1 до всех остальных ответов
PRINT '=== Запрос 6: Кратчайшие пути от ReplyID=1 ===';
WITH Paths AS (
    SELECT 
        START_NODE.ReplyID AS StartReplyID,
        LAST_VALUE(END_NODE.ReplyID) WITHIN GROUP (GRAPH PATH) AS EndReplyID,
        STRING_AGG(CAST(END_NODE.ReplyID AS NVARCHAR), ' -> ') WITHIN GROUP (GRAPH PATH) AS ReplyPath,
        COUNT(END_NODE.ReplyID) WITHIN GROUP (GRAPH PATH) AS PathLength
    FROM Replies AS START_NODE,
         ReplyToReply FOR PATH AS rtr,
         Replies FOR PATH AS END_NODE
    WHERE MATCH(SHORTEST_PATH(START_NODE(-(rtr)->END_NODE)+))
        AND START_NODE.ReplyID = 1
)
SELECT StartReplyID, EndReplyID, ReplyPath, PathLength
FROM Paths
ORDER BY PathLength;
GO

-- Запрос 7: Найти пути от ответа 5 до ответа 9 с ограничением глубины 1-3 шага
PRINT '=== Запрос 7: Путь от ReplyID=5 до ReplyID=9 (максимум 3 шага) ===';
WITH Paths AS (
    SELECT 
        START_NODE.ReplyID AS StartReplyID,
        LAST_VALUE(END_NODE.ReplyID) WITHIN GROUP (GRAPH PATH) AS EndReplyID,
        STRING_AGG(
            CAST(END_NODE.ReplyID AS NVARCHAR) + '(' + rtr.RelationType + ')', 
            ' -> '
        ) WITHIN GROUP (GRAPH PATH) AS ReplyPathWithRelation,
        COUNT(END_NODE.ReplyID) WITHIN GROUP (GRAPH PATH) AS PathLength
    FROM Replies AS START_NODE,
         ReplyToReply FOR PATH AS rtr,
         Replies FOR PATH AS END_NODE
    WHERE MATCH(SHORTEST_PATH(START_NODE(-(rtr)->END_NODE){1,3}))
        AND START_NODE.ReplyID = 5
)
SELECT StartReplyID, EndReplyID, ReplyPathWithRelation, PathLength
FROM Paths
WHERE EndReplyID = 9;
GO

-- 7. ДОПОЛНИТЕЛЬНЫЕ ЗАПРОСЫ ДЛЯ ПРОВЕРКИ РАБОТЫ

-- Проверка 1: Общее количество узлов каждого типа
PRINT '=== Статистика узлов ===';
SELECT 'Users' AS NodeType, COUNT(*) AS Count FROM Users
UNION ALL
SELECT 'Topics', COUNT(*) FROM Topics
UNION ALL
SELECT 'Replies', COUNT(*) FROM Replies
UNION ALL
SELECT 'Moderators', COUNT(*) FROM Moderators;
GO

-- Проверка 2: Общее количество ребер каждого типа
PRINT '=== Статистика ребер ===';
SELECT 'UserCreatesTopic' AS EdgeType, COUNT(*) AS Count FROM UserCreatesTopic
UNION ALL
SELECT 'UserWritesReply', COUNT(*) FROM UserWritesReply
UNION ALL
SELECT 'ReplyBelongsTopic', COUNT(*) FROM ReplyBelongsTopic
UNION ALL
SELECT 'ModeratorControlsTopic', COUNT(*) FROM ModeratorControlsTopic
UNION ALL
SELECT 'ReplyToReply', COUNT(*) FROM ReplyToReply;
GO

-- Проверка 3: Показать все связи (для визуализации)
PRINT '=== Все связи пользователь-тема ===';
SELECT u.UserName, t.Title, ct.CreateDate
FROM Users u, UserCreatesTopic ct, Topics t
WHERE MATCH(u-(ct)->t);
GO

-- Возвращаем базу в обычный режим
ALTER DATABASE ForumGraphDB SET MULTI_USER;
GO

PRINT '=== СКРИПТ УСПЕШНО ВЫПОЛНЕН ===';
PRINT '=== Все таблицы созданы и заполнены! ===';
GO