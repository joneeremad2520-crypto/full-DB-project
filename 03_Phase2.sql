/*
    Blog Platform - Phase 2
    Modifying Data, Retrieving Data & Views

    IMPORTANT:
    - Run this script on the existing BlogDB database from Phase 1.
    - Do NOT run SQLQuery2.sql or SQLQuery3.sql again.
    - This script does not create, alter, or drop any original table or constraint.
    - Run the script one time on the existing database.
*/

USE BlogDB;
GO

/* =========================================================
   PART 1 - MODIFYING DATA
   INSERT, UPDATE, DELETE, TRUNCATE
   ========================================================= */

-- 1.1 Insert 5 rows into Users (parent table).
INSERT INTO Users (username, email, password)
VALUES
('phase2_user1', 'phase2_user1@mail.com', 'pass123'),
('phase2_user2', 'phase2_user2@mail.com', 'pass123'),
('phase2_user3', 'phase2_user3@mail.com', 'pass123'),
('phase2_user4', 'phase2_user4@mail.com', 'pass123'),
('phase2_user5', 'phase2_user5@mail.com', 'pass123');
GO

-- 1.2 Insert 5 rows into Categories.
INSERT INTO Categories (category_name, description)
VALUES
('phase2_cat1', 'Technology posts'),
('phase2_cat2', 'Education posts'),
('phase2_cat3', 'Programming posts'),
('phase2_cat4', 'Database posts'),
('phase2_cat5', 'General posts');
GO

-- 1.3 Insert 5 rows into Tags.
INSERT INTO Tags (tag_name)
VALUES
('phase2_tag1'),
('phase2_tag2'),
('phase2_tag3'),
('phase2_tag4'),
('phase2_tag5');
GO

-- 1.4 Insert 5 rows into Posts.
-- Users and Categories are inserted first because Posts has foreign keys to them.
INSERT INTO Posts (user_id, category_id, title, content, status)
SELECT U.user_id, C.category_id, V.title, V.content, V.status
FROM
(
    VALUES
    ('phase2_user1', 'phase2_cat1', 'P2 Post 1', 'Introduction to technology', 'Published'),
    ('phase2_user2', 'phase2_cat2', 'P2 Post 2', 'How to study effectively', 'Published'),
    ('phase2_user3', 'phase2_cat3', 'P2 Post 3', 'Learning programming basics', 'Draft'),
    ('phase2_user4', 'phase2_cat4', 'P2 Post 4', 'Database fundamentals', 'Published'),
    ('phase2_user5', 'phase2_cat5', 'P2 Post 5', 'A general blog post', 'Archived')
) AS V(username, category_name, title, content, status)
INNER JOIN Users U ON U.username = V.username
INNER JOIN Categories C ON C.category_name = V.category_name;
GO

-- 1.5 Insert 5 rows into Comments.
-- Comments depends on Users and Posts.
INSERT INTO Comments (user_id, post_id, content)
SELECT U.user_id, P.post_id, V.content
FROM
(
    VALUES
    ('phase2_user2', 'P2 Post 1', 'Very useful post'),
    ('phase2_user3', 'P2 Post 2', 'Thank you for sharing'),
    ('phase2_user4', 'P2 Post 3', 'Good explanation'),
    ('phase2_user5', 'P2 Post 4', 'I learned something new'),
    ('phase2_user1', 'P2 Post 5', 'Nice article')
) AS V(username, title, content)
INNER JOIN Users U ON U.username = V.username
INNER JOIN Posts P ON P.title = V.title;
GO

-- 1.6 Insert 5 rows into Post_Tags (many-to-many linking table).
INSERT INTO Post_Tags (post_id, tag_id)
SELECT P.post_id, T.tag_id
FROM
(
    VALUES
    ('P2 Post 1', 'phase2_tag1'),
    ('P2 Post 2', 'phase2_tag2'),
    ('P2 Post 3', 'phase2_tag3'),
    ('P2 Post 4', 'phase2_tag4'),
    ('P2 Post 5', 'phase2_tag5')
) AS V(title, tag_name)
INNER JOIN Posts P ON P.title = V.title
INNER JOIN Tags T ON T.tag_name = V.tag_name;
GO

-- 1.7 Insert 5 rows into Likes.
INSERT INTO Likes (user_id, post_id)
SELECT U.user_id, P.post_id
FROM
(
    VALUES
    ('phase2_user1', 'P2 Post 2'),
    ('phase2_user2', 'P2 Post 3'),
    ('phase2_user3', 'P2 Post 4'),
    ('phase2_user4', 'P2 Post 5'),
    ('phase2_user5', 'P2 Post 1')
) AS V(username, title)
INNER JOIN Users U ON U.username = V.username
INNER JOIN Posts P ON P.title = V.title;
GO

-- 1.8 Insert 5 rows into Stories.
INSERT INTO Stories (user_id, content, image_url)
SELECT U.user_id, V.content, V.image_url
FROM
(
    VALUES
    ('phase2_user1', 'My first story', 'story1.jpg'),
    ('phase2_user2', 'Learning SQL Server', 'story2.jpg'),
    ('phase2_user3', 'Working on my blog', 'story3.jpg'),
    ('phase2_user4', 'Database project update', 'story4.jpg'),
    ('phase2_user5', 'Have a great day', 'story5.jpg')
) AS V(username, content, image_url)
INNER JOIN Users U ON U.username = V.username;
GO

-- 1.9 UPDATE statement 1: change one user's email.
UPDATE Users
SET email = 'phase2_user1_new@mail.com'
WHERE username = 'phase2_user1';
GO

-- 1.10 UPDATE statement 2: change a post status.
UPDATE Posts
SET status = 'Published'
WHERE title = 'P2 Post 3';
GO

-- 1.11 DELETE statement 1: delete one sample comment.
DELETE FROM Comments
WHERE content = 'Very useful post';
GO

-- 1.12 DELETE statement 2: delete one sample story.
DELETE FROM Stories
WHERE content = 'My first story';
GO

-- 1.13 TRUNCATE demonstration.
-- Comments has no table referencing it through a foreign key.
-- Use a temporary demonstration table so the original Comments data is not erased.
CREATE TABLE #Comments_Truncate_Demo
(
    comment_id INT,
    comment_text VARCHAR(255)
);

INSERT INTO #Comments_Truncate_Demo (comment_id, comment_text)
SELECT comment_id, CAST(content AS VARCHAR(255))
FROM Comments
WHERE content IS NOT NULL;

TRUNCATE TABLE #Comments_Truncate_Demo;

DROP TABLE #Comments_Truncate_Demo;
GO


/* =========================================================
   PART 2 - SELECT & SUB-QUERIES
   Aliases, WHERE, ORDER BY, AND/OR, LIKE, IN, BETWEEN
   ========================================================= */

-- Query 1: Column aliases, WHERE with AND, and ORDER BY ASC.
SELECT
    username AS [User Name],
    email AS [Email Address]
FROM Users
WHERE username LIKE 'phase2_user%'
  AND email LIKE '%@mail.com'
ORDER BY username ASC;
GO

-- Query 2: Table alias, IN, and ORDER BY DESC.
SELECT
    P.title AS [Post Title],
    P.status AS [Post Status]
FROM Posts AS P
WHERE P.status IN ('Published', 'Draft')
ORDER BY P.title DESC;
GO

-- Query 3: BETWEEN and OR.
-- The date range is relative to the current date.
SELECT
    story_id AS [Story ID],
    content AS [Story Content],
    created_at AS [Created Date]
FROM Stories
WHERE created_at BETWEEN DATEADD(DAY, -30, GETDATE()) AND DATEADD(DAY, 1, GETDATE())
   OR content LIKE '%SQL%'
ORDER BY created_at DESC;
GO

-- Query 4: Sub-query.
-- Display posts written by users whose usernames start with phase2_user.
SELECT
    title,
    status
FROM Posts
WHERE user_id IN
(
    SELECT user_id
    FROM Users
    WHERE username LIKE 'phase2_user%'
);
GO


/* =========================================================
   PART 3 - JOINS
   INNER, LEFT, RIGHT, FULL OUTER
   ========================================================= */

-- 3.1 INNER JOIN: posts with their users.
SELECT
    P.title,
    U.username
FROM Posts P
INNER JOIN Users U
    ON P.user_id = U.user_id;
GO

-- 3.2 LEFT JOIN: all users, including users without posts.
SELECT
    U.username,
    P.title
FROM Users U
LEFT JOIN Posts P
    ON U.user_id = P.user_id;
GO

-- 3.3 RIGHT JOIN: all categories, including categories without posts.
SELECT
    C.category_name,
    P.title
FROM Posts P
RIGHT JOIN Categories C
    ON P.category_id = C.category_id;
GO

-- 3.4 FULL OUTER JOIN: all users and all posts, matched when possible.
SELECT
    U.username,
    P.title
FROM Users U
FULL OUTER JOIN Posts P
    ON U.user_id = P.user_id;
GO

-- 3.5 JOIN 3 tables: Posts, Users, and Categories.
SELECT
    P.title,
    U.username,
    C.category_name
FROM Posts P
INNER JOIN Users U
    ON P.user_id = U.user_id
INNER JOIN Categories C
    ON P.category_id = C.category_id;
GO


/* =========================================================
   PART 4 - AGGREGATION & GROUPING
   COUNT, SUM, AVG, MAX, MIN, GROUP BY, HAVING
   ========================================================= */

-- 4.1 COUNT: number of posts for each user.
SELECT
    U.username,
    COUNT(P.post_id) AS [Number Of Posts]
FROM Users U
LEFT JOIN Posts P
    ON U.user_id = P.user_id
GROUP BY U.username;
GO

-- 4.2 SUM: total number of characters in comments for each post.
SELECT
    P.title,
    SUM(LEN(CAST(C.content AS VARCHAR(MAX)))) AS [Total Comment Characters]
FROM Posts P
INNER JOIN Comments C
    ON P.post_id = C.post_id
GROUP BY P.title;
GO

-- 4.3 AVG: average comment length for each post.
SELECT
    P.title,
    AVG(CAST(LEN(CAST(C.content AS VARCHAR(MAX))) AS DECIMAL(10,2))) AS [Average Comment Length]
FROM Posts P
INNER JOIN Comments C
    ON P.post_id = C.post_id
GROUP BY P.title;
GO

-- 4.4 MAX: longest comment length.
SELECT
    MAX(LEN(CAST(content AS VARCHAR(MAX)))) AS [Longest Comment]
FROM Comments;
GO

-- 4.5 MIN: shortest comment length.
SELECT
    MIN(LEN(CAST(content AS VARCHAR(MAX)))) AS [Shortest Comment]
FROM Comments;
GO

-- 4.6 GROUP BY with HAVING: users who have at least one post.
SELECT
    U.username,
    COUNT(P.post_id) AS [Number Of Posts]
FROM Users U
INNER JOIN Posts P
    ON U.user_id = P.user_id
GROUP BY U.username
HAVING COUNT(P.post_id) >= 1;
GO


/* =========================================================
   PART 5 - VIEWS
   Create 2 views, select from them, then drop 1 view.
   ========================================================= */

-- 5.1 View on one table only.
CREATE OR ALTER VIEW vw_Phase2_Posts
AS
SELECT
    post_id,
    title,
    status,
    created_at
FROM Posts;
GO

-- 5.2 View using JOIN and GROUP BY.
CREATE OR ALTER VIEW vw_Phase2_UserPostCounts
AS
SELECT
    U.user_id,
    U.username,
    COUNT(P.post_id) AS total_posts
FROM Users U
LEFT JOIN Posts P
    ON U.user_id = P.user_id
GROUP BY U.user_id, U.username;
GO

-- 5.3 Use the first view.
SELECT *
FROM vw_Phase2_Posts;
GO

-- 5.4 Use the second view.
SELECT *
FROM vw_Phase2_UserPostCounts;
GO

-- 5.5 Drop one view as required.
DROP VIEW vw_Phase2_Posts;
GO

-- The view vw_Phase2_UserPostCounts remains in the database.
-- End of Phase 2.
