-- ============================================================================
-- INSTAGRAM DATABASE CLONE: EXPLORATORY DATA ANALYSIS QUERIES
-- Environment: MySQL (Workbench & Command Line Client)
-- ============================================================================

USE ig_clone;

-- ----------------------------------------------------------------------------
-- Challenge 1: User Retention & Loyalty
-- Question: We want to reward our users who have been around the longest. 
--           Find the 5 oldest users.
-- ----------------------------------------------------------------------------
SELECT * 
FROM users
ORDER BY created_at ASC
LIMIT 5;

-- ----------------------------------------------------------------------------
-- Challenge 2: Acquisition Timing
-- Question: What day of the week do most users register on? 
--           We need to figure out when to schedule an ad campaign.
-- ----------------------------------------------------------------------------
SELECT 
    DAYNAME(created_at) AS day_of_week, 
    COUNT(*) AS number_of_registrations 
FROM users
GROUP BY day_of_week
ORDER BY number_of_registrations DESC
LIMIT 2;

-- ----------------------------------------------------------------------------
-- Challenge 3: Inactive User Segmentation
-- Question: We want to target our inactive users with an email campaign. 
--           Find the users who have never posted a photo.
-- ----------------------------------------------------------------------------
SELECT 
    u.id, 
    u.username
FROM users u
LEFT JOIN photos p ON u.id = p.user_id
WHERE p.id IS NULL
ORDER BY u.id;

-- ----------------------------------------------------------------------------
-- Challenge 4: Top Content Performance
-- Question: We are running a new contest to see who can get the most likes 
--           on a single photo. Who won?
-- ----------------------------------------------------------------------------
WITH most_likes AS (
    SELECT 
        photo_id, 
        COUNT(*) AS number_of_likes 
    FROM likes  
    GROUP BY photo_id
    ORDER BY number_of_likes DESC
    LIMIT 1
)
SELECT 
    users.username, 
    photos.id AS photo_id, 
    number_of_likes 
FROM most_likes
INNER JOIN photos ON photos.id = most_likes.photo_id
INNER JOIN users ON photos.user_id = users.id;

-- ----------------------------------------------------------------------------
-- Challenge 5: Posting Frequency
-- Question: Our investors want to know... How many times does the average user post?
-- ----------------------------------------------------------------------------
WITH photos_per_user AS (
    SELECT 
        users.id AS user_id, 
        COUNT(photos.id) AS total_photos 
    FROM users
    LEFT JOIN photos ON photos.user_id = users.id
    GROUP BY users.id
)
SELECT 
    COUNT(*) AS total_users, 
    SUM(total_photos) AS total_photos, 
    ROUND(AVG(total_photos), 2) AS avg_photos_per_user 
FROM photos_per_user;

-- ----------------------------------------------------------------------------
-- Challenge 6: Content Trends
-- Question: A brand wants to know which hashtags to use in a post. 
--           What are the top 5 most commonly used hashtags?
-- ----------------------------------------------------------------------------
SELECT 
    tags.tag_name, 
    COUNT(*) AS appearance_per_tag 
FROM photo_tags
INNER JOIN tags ON photo_tags.tag_id = tags.id
GROUP BY tags.tag_name, tags.id
ORDER BY appearance_per_tag DESC
LIMIT 7; -- Included 7 results because 5th, 6th, and 7th place are tied

-- ----------------------------------------------------------------------------
-- Challenge 7: Bot / Anomalous Activity Detection
-- Question: Find users who have liked every single photo on the site.
-- ----------------------------------------------------------------------------
SELECT 
    likes.user_id, 
    users.username, 
    COUNT(*) AS photos_liked 
FROM likes
JOIN users ON users.id = likes.user_id
GROUP BY likes.user_id, users.username
HAVING photos_liked = (SELECT COUNT(*) FROM photos);
