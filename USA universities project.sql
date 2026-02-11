# Creating the database

CREATE DATABASE universities_db;

# Creating University Tables

CREATE TABLE universities (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255),
    country VARCHAR(100),
    `rank` INT,
    score DECIMAL(5,2)
);

# Inserting dataset

INSERT INTO universities (name, country, `rank`, score) VALUES
('Massachusetts Institute of Technology', 'USA', 1, 100.00),
('Stanford University', 'USA', 2, 98.30),
('University of Oxford', 'UK', 3, 97.40);

SELECT * FROM universities;

# Filtering by Country

SELECT name, country, `rank`, score
FROM universities
WHERE country = 'USA';

# Top ranked university

SELECT name, `rank`, score
FROM universities
ORDER BY `rank` ASC
LIMIT 1;

# Aggregations / Counts

# Counts per University

SELECT country, COUNT(*) AS total_universities
FROM universities
GROUP BY country;

# Average score per country

SELECT country, AVG(score) AS avg_score
FROM universities
GROUP BY country;

# Top 3 Universities globally

SELECT name, country, `rank`, score
FROM universities
ORDER BY score DESC
LIMIT 3;

# Finding universities with score above 95

SELECT name, country, score
FROM universities
WHERE score > 95
ORDER BY score DESC;

# Ranking universities by score per country

SELECT name, country, score,
       RANK() OVER (PARTITION BY country ORDER BY score DESC) AS country_rank
FROM universities;

# Finding the gap betweem global ranks

SELECT name, `rank`, LEAD(`rank`) OVER (ORDER BY `rank`) AS next_rank
FROM universities;

# Finding the biggest jump in ranks

WITH ranked AS (
    SELECT
        name,
        `rank`,
        LEAD(`rank`) OVER(ORDER BY `rank`) AS next_rank,
        LEAD(`rank`) OVER(ORDER BY `rank`) - `rank` AS rank_gap
	FROM universities
)
SELECT *
FROM ranked
ORDER BY rank_gap DESC
LIMIT 1;

# Filtering by Countries

SELECT name, country, `rank`, score,
       LEAD(`rank`) OVER(PARTITION BY country ORDER BY `rank`) AS next_rank,
       LEAD(`rank`) OVER(PARTITION BY country ORDER BY `rank`) - `rank` AS country_rank_gap
FROM universities;

# Top N universities by country

SELECT name, country, `rank`, score
FROM universities u1
WHERE `rank` <= 3
ORDER BY country, `rank`;

# Rank gap within each country

SELECT name, country, `rank`, score,
       LEAD(`rank`) OVER(PARTITION BY country ORDER BY `rank`) AS next_rank,
       LEAD(`rank`) OVER(PARTITION BY country ORDER BY `rank`) - `rank` AS rank_gap
FROM universities
ORDER BY country, `rank`;

# Average score per country

SELECT country, AVG(score) AS avg_score, COUNT(*) AS total_universities
FROM universities
GROUP BY country
ORDER BY avg_score DESC;

# Country-specific filtering + ranking

SELECT country, name, score
FROM (
   SELECT name, country, score,
          RANK() OVER(PARTITION BY country ORDER BY score DESC) AS country_rank
   FROM universities
) ranked
WHERE country_rank = 1;

# Country ranking summary

SELECT country,
	   COUNT(*) AS total_universities,
       AVG(score) AS avg_score,
       MIN(score) AS min_score,
       MAX(score) AS max_score
FROM universities
GROUP BY country
ORDER BY avg_score DESC;

# Global vs Country Rank

SELECT name, country, `rank` AS global_rank, score,
       RANK() OVER(PARTITION BY country ORDER BY score DESC) AS country_rank
FROM universities
ORDER BY country, country_rank;

# Saving filtered ranking as a new table

CREATE TABLE country_ranked_universities AS
SELECT 
    name,
    country,
    score,
    RANK() OVER(PARTITION BY country ORDER BY score DESC) AS country_rank
FROM universities;









