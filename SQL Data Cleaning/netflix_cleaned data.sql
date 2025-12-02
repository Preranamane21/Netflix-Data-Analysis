--Step1 :Data Cleaning using SQL for Netfilx Data Analysis Project.

USE NetflixData_Cleaning;

select * from netflix;
--Treat The Nulls
SELECT 
    SUM(CASE WHEN director IS NULL OR director = '' THEN 1 ELSE 0 END) AS director_nulls,
    SUM(CASE WHEN country IS NULL OR country = '' THEN 1 ELSE 0 END) AS country_nulls,
    SUM(CASE WHEN rating IS NULL OR rating = '' THEN 1 ELSE 0 END) AS rating_nulls,
    SUM(CASE WHEN duration IS NULL OR duration = '' THEN 1 ELSE 0 END) AS duration_nulls
FROM netflix;

--Replace Nulls OR Blanks
UPDATE netflix
SET director = 'Not Available'
WHERE director IS NULL OR director = '';

UPDATE netflix
SET country = 'Unknown'
WHERE country IS NULL OR country = '';

UPDATE netflix
SET rating = 'Not Rated'
WHERE rating IS NULL OR rating = '';

UPDATE netflix
SET duration = '0 min'
WHERE duration IS NULL OR duration = '';

--Treat the duplicates
SELECT show_id, COUNT(*) AS duplicate_count
FROM netflix
GROUP BY show_id
HAVING COUNT(*) > 1;

--Remov Duplicates

WITH duplicates AS (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY show_id ORDER BY show_id) AS rn
    FROM netflix
)
DELETE FROM duplicates WHERE rn > 1;

--Populate missing rows
UPDATE netflix
SET director = 'Director Unknown'
WHERE director = 'Not Available'
  AND type = 'Movie';

UPDATE netflix
SET rating = 'Not Rated'
WHERE rating = '' OR rating IS NULL;

UPDATE netflix
SET country = 'Unknown'
WHERE country = '' OR country IS NULL;

--Drop Unneeded Columns
ALTER TABLE netflix
DROP COLUMN listed_in;

--Split Columns
--Split Duration("90 min") to duration value + duration unit
--add new columns
ALTER TABLE netflix
ADD duration_value INT,
    duration_unit NVARCHAR(20);

--Populate split columns using CHARINDEX
UPDATE netflix
SET 
    duration_value = TRY_CAST(LEFT(duration, CHARINDEX(' ', duration + ' ') - 1) AS INT),
    duration_unit = LTRIM(RIGHT(duration, LEN(duration) - CHARINDEX(' ', duration + ' ')));


--Convert date_added to proper DATE format
--add new cleaned column
ALTER TABLE netflix
ADD date_added_clean DATE;

--convert and fill
UPDATE netflix
SET date_added_clean = TRY_CONVERT(DATE, date_added);

--drop unneeded column(date_added)
ALTER TABLE netflix
DROP COLUMN date_added;

--create final cleaned Table
SELECT 
    show_id,
    type,
    title,
    director,
    country,
    date_added_clean AS date_added,
    release_year,
    rating,
    duration_value,
    duration_unit
INTO netflix_cleaned
FROM netflix;

--verify cleaned data
SELECT COUNT(*) AS Total_Rows FROM netflix_cleaned;

SELECT TOP 20 * FROM netflix_cleaned;

--check for remaining nulls
SELECT 
    SUM(CASE WHEN director IS NULL THEN 1 ELSE 0 END) AS null_director,
    SUM(CASE WHEN duration_value IS NULL THEN 1 ELSE 0 END) AS null_durationvalue
FROM netflix_cleaned;

select * from netflix_cleaned;



