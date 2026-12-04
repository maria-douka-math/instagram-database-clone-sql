# Instagram Database Clone & Data Analysis (MySQL)

## Project Overview
This repository contains the relational database schema, automated database triggers, and analytical SQL queries for a social media platform modeled after Instagram. The project demonstrates relational data modeling, data integrity enforcement, and exploratory data analysis using **MySQL**.

## Repository Structure
* `01_schema_and_triggers.sql`: DDL statements creating the normalized relational schema (7 core tables + 1 audit table) along with automated `BEFORE INSERT` and `AFTER DELETE` triggers.
* `02_data_analysis_queries.sql`: Analytical SQL queries answering key user-engagement and platform-activity questions.

## Database Architecture
The database consists of 7 interconnected core tables with Primary Key, Foreign Key, and `UNIQUE` constraints, plus an audit table for tracking historical changes:
* **`users`**: Stores user profiles and registration timestamps.
* **`photos`**: Stores uploaded media URLs linked to `users`.
* **`comments`**: Stores user comments linked to both `photos` and `users`.
* **`likes`**: Junction table with a composite primary key `(user_id, photo_id)` preventing duplicate likes.
* **`follows`**: Self-referencing junction table modeling follower/followee relationships with a composite primary key `(follower_id, followee_id)`.
* **`tags` & `photo_tags`**: Models the many-to-many relationship between photos and hashtags.
* **`unfollows`**: Audit log table capturing removed follow relationships.

## Automated Database Triggers
To maintain data integrity and track user activity automatically at the database level, two triggers were implemented:
1. **`prevent_self_follows` (`BEFORE INSERT` on `follows`)**: Validates incoming records and raises a custom SQL error (`SQLSTATE '45000'`) if `follower_id = followee_id`.
2. **`capture_unfollow` (`AFTER DELETE` on `follows`)**: Automatically logs `OLD.follower_id` and `OLD.followee_id` into the `unfollows` audit table whenever a follow relationship is deleted.

## Key Analytical Questions Explored (`02_data_analysis_queries.sql`)
Using **CTEs (`WITH`)**, **`LEFT` / `INNER JOIN`s**, **`GROUP BY`**, and **`HAVING` with subqueries**, the analysis addresses the following business questions:
1. **User Retention & Loyalty**: Identifying the 5 longest-standing users on the platform.
2. **Acquisition Timing**: Determining which day of the week sees the highest volume of new user registrations.
3. **Inactive User Segmentation**: Identifying registered users who have never posted a photo (`LEFT JOIN` / `IS NULL`).
4. **Top Content Performance**: Finding the single most-liked photo and its creator.
5. **Posting Frequency**: Calculating the average number of posts per user across the platform.
6. **Content Trends**: Ranking the top 5 most frequently used hashtags.
7. **Bot / Anomalous Activity Detection**: Identifying accounts that have liked every single photo on the platform using `HAVING` and scalar subqueries.

## Tools Used
* **MySQL** (MySQL Workbench & MySQL Command Line Client)

