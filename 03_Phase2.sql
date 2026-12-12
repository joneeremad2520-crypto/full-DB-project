USE BlogDB;
GO

/* =========================================================
   PART 1 - MODIFYING DATA
   We add, update, and delete data in our tables.
   We also use TRUNCATE on a temporary table.
   ========================================================= */

-- Insert 5 users into the Users table.
INSERT INTO Users (username, email, password)
VALUES
('phase2_user1', 'phase2_user1@mail.com', 'pass123'),
('phase2_user2', 'phase2_user2@mail.com', 'pass123'),
('phase2_user3', 'phase2_user3@mail.com', 'pass123'),
('phase2_user4', 'phase2_user4@mail.com', 'pass123'),
('phase2_user5', 'phase2_user5@mail.com', 'pass123');
GO

-- Insert 5 categories into the Categories table.
INSERT INTO Categories (category_name, description)
VALUES
('phase2_cat1', 'Technology posts'),
('phase2_cat2', 'Education posts'),
('phase2_cat3', 'Programming posts'),
('phase2_cat4', 'Database posts'),
('phase2_cat5', 'General posts');
GO

-- Insert 5 tags into the Tags table.
INSERT INTO Tags (tag_name)
VALUES
('phase2_tag1'),
('phase2_tag2'),
('phase2_tag3'),
('phase2_tag4'),
('phase2_tag5');
GO

-- Insert 5 posts using the users and categories added before.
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

-- Insert 5 comments for the posts.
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

-- Add tags to posts using the Post_Tags table.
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

-- Add 5 likes to different posts.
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

-- Insert 5 stories for the users.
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

-- Update the email of the first sample user.
UPDATE Users
SET email = 'phase2_user1_new@mail.com'
WHERE username = 'phase2_user1';
GO

-- Update the status of one post.
UPDATE Posts
SET status = 'Published'
WHERE title = 'P2 Post 3';
GO

-- Delete one comment from the Comments table.
DELETE FROM Comments
WHERE content = 'Very useful post';
GO

-- Delete one story from the Stories table.
DELETE FROM Stories
WHERE content = 'My first story';
GO

-- Use a temporary table to show how TRUNCATE works.
CREATE TABLE #Comments_Truncate_Demo
(
    comment_id INT,
    comment_text VARCHAR(255)
);

-- Copy comments into the temporary table.
INSERT INTO #Comments_Truncate_Demo (comment_id, comment_text)
SELECT comment_id, CAST(content AS VARCHAR(255))
FROM Comments
WHERE content IS NOT NULL;

-- Remove all rows from the temporary table.
TRUNCATE TABLE #Comments_Truncate_Demo;

-- Delete the temporary table.
DROP TABLE #Comments_Truncate_Demo;
GO


/* =========================================================
   PART 2 - SELECT & SUB-QUERIES
   We retrieve data using SELECT, WHERE, aliases, and ORDER BY.
   We also use conditions and a sub-query.
   ========================================================= */

-- Query 1: Select users and use column aliases.
SELECT
    username AS [User Name],
    email AS [Email Address]
FROM Users
WHERE username LIKE 'phase2_user%'
  AND email LIKE '%@mail.com'
ORDER BY username ASC;
GO

-- Query 2: Select posts using a table alias and IN.
SELECT
    P.title AS [Post Title],
    P.status AS [Post Status]
FROM Posts AS P
WHERE P.status IN ('Published', 'Draft')
ORDER BY P.title DESC;
GO

-- Query 3: Select stories using BETWEEN and OR.
SELECT
    story_id AS [Story ID],
    content AS [Story Content],
    created_at AS [Created Date]
FROM Stories
WHERE created_at BETWEEN DATEADD(DAY, -30, GETDATE()) AND DATEADD(DAY, 1, GETDATE())
   OR content LIKE '%SQL%'
ORDER BY created_at DESC;
GO

-- Query 4: Use a sub-query to get posts written by sample users.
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
   We use the four join types and join three tables.
   ========================================================= */

-- INNER JOIN: Show posts with their users.
SELECT
    P.title,
    U.username
FROM Posts P
INNER JOIN Users U
    ON P.user_id = U.user_id;
GO

-- LEFT JOIN: Show all users, even if they have no posts.
SELECT
    U.username,
    P.title
FROM Users U
LEFT JOIN Posts P
    ON U.user_id = P.user_id;
GO

-- RIGHT JOIN: Show all categories, even if they have no posts.
SELECT
    C.category_name,
    P.title
FROM Posts P
RIGHT JOIN Categories C
    ON P.category_id = C.category_id;
GO

-- FULL OUTER JOIN: Show all users and posts.
SELECT
    U.username,
    P.title
FROM Users U
FULL OUTER JOIN Posts P
    ON U.user_id = P.user_id;
GO

-- Join three tables: Posts, Users, and Categories.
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
   We use COUNT, SUM, AVG, MAX, and MIN.
   We also use GROUP BY and HAVING.
   ========================================================= */

-- COUNT: Count the posts for each user.
SELECT
    U.username,
    COUNT(P.post_id) AS [Number Of Posts]
FROM Users U
LEFT JOIN Posts P
    ON U.user_id = P.user_id
GROUP BY U.username;
GO

-- SUM: Get the total number of comment characters for each post.
SELECT
    P.title,
    SUM(LEN(CAST(C.content AS VARCHAR(MAX)))) AS [Total Comment Characters]
FROM Posts P
INNER JOIN Comments C
    ON P.post_id = C.post_id
GROUP BY P.title;
GO

-- AVG: Get the average comment length for each post.
SELECT
    P.title,
    AVG(CAST(LEN(CAST(C.content AS VARCHAR(MAX))) AS DECIMAL(10,2))) AS [Average Comment Length]
FROM Posts P
INNER JOIN Comments C
    ON P.post_id = C.post_id
GROUP BY P.title;
GO

-- MAX: Get the longest comment length.
SELECT
    MAX(LEN(CAST(content AS VARCHAR(MAX)))) AS [Longest Comment]
FROM Comments;
GO

-- MIN: Get the shortest comment length.
SELECT
    MIN(LEN(CAST(content AS VARCHAR(MAX)))) AS [Shortest Comment]
FROM Comments;
GO

-- GROUP BY and HAVING: Show users who have at least one post.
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
   We create two views, select data from them, and drop one view.
   ========================================================= */

-- Create the first view using the Posts table only.
CREATE OR ALTER VIEW vw_Phase2_Posts
AS
SELECT
    post_id,
    title,
    status,
    created_at
FROM Posts;
GO

-- Create the second view using JOIN and GROUP BY.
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

-- Select data from the first view.
SELECT *
FROM vw_Phase2_Posts;
GO

-- Select data from the second view.
SELECT *
FROM vw_Phase2_UserPostCounts;
GO

-- Drop the first view as required.
DROP VIEW vw_Phase2_Posts;
GO

