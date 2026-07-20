CREATE database world_layoffs;

-- SQL Data Cleaning Practice Questions
 
USE world_layoffs;

-- 1. Create a staging table with the same structure as the layoffs table.
CREATE table world_staging LIKE layoffs;

-- Copy all the data from the layoffs table into the staging table.

INSERT INTO world_staging (company, location, industry, total_laid_off, percentage_laid_off, date, stage, country, funds_raised_millions)
SELECT company, location, industry, total_laid_off, percentage_laid_off, date, stage, country, funds_raised_millions
FROM layoffs;

-- Display all records from the staging table.

SELECT * FROM world_staging;

-- Find duplicate records based on company, industry, total_laid_off, and date.

SELECT
    company,
    industry,
    total_laid_off,
    `date`,
    COUNT(*) AS duplicate_count
FROM staging
GROUP BY
    company,
    industry,
    total_laid_off,
    `date`
HAVING COUNT(*) > 1;

-- Find complete duplicate records using all relevant columns 
-- (company, location, industry, total_laid_off, percentage_laid_off, date, stage,
--  country, and funds_raised_millions).

SELECT
    company,
    location,
    industry,
    total_laid_off,
    percentage_laid_off,
    `date`,
    stage,
    country,
    funds_raised_millions,
    COUNT(*) AS duplicate_count
FROM staging
GROUP BY
    company,
    location,
    industry,
    total_laid_off,
    percentage_laid_off,
    `date`,
    stage,
    country,
    funds_raised_millions
HAVING COUNT(*) > 1;

-- Display only the duplicate records.

SELECT *
FROM staging
WHERE (
    company,
    location,
    industry,
    total_laid_off,
    percentage_laid_off,
    `date`,
    stage,
    country,
    funds_raised_millions
) IN (
    SELECT
        company,
        location,
        industry,
        total_laid_off,
        percentage_laid_off,
        `date`,
        stage,
        country,
        funds_raised_millions
    FROM staging
    GROUP BY
        company,
        location,
        industry,
        total_laid_off,
        percentage_laid_off,
        `date`,
        stage,
        country,
        funds_raised_millions
    HAVING COUNT(*) > 1
);

-- Create a new table named layoffs_staging2.

CREATE TABLE layoffs_staging2
LIKE layoffs_staging;

INSERT INTO layoffs_staging2
SELECT *
FROM layoffs_staging;

-- Insert data into layoffs_staging2 and generate a row_num column using ROW_NUMBER().

INSERT INTO layoffs_staging2

SELECT *,
ROW_NUMBER() OVER(
PARTITION BY
company,
location,
industry,
total_laid_off,
percentage_laid_off,
`date`,
stage,
country,
funds_raised_millions
) AS row_num
FROM layoffs_staging;


-- Delete all duplicate records while keeping only the first occurrence.
DELETE
FROM layoffs_staging2
WHERE row_num > 1;
--  Display all unique industries.
SELECT DISTINCT industry
FROM layoffs_staging2;
--  Find all rows where the industry column is NULL or empty.
SELECT *
FROM layoffs_staging2
WHERE industry IS NULL
   OR industry = '';
--  Replace all empty ('') values in the industry column with NULL.
UPDATE layoffs_staging2
SET industry = NULL
WHERE industry = '';

-- . Fill missing industry values using another row with the same company name.
UPDATE layoffs_staging2 t1
JOIN layoffs_staging2 t2
ON t1.company = t2.company
SET t1.industry = t2.industry
WHERE t1.industry IS NULL
AND t2.industry IS NOT NULL;
--  Standardize the industry column by replacing all variations of "Crypto" with a single value (Crypto).
UPDATE layoffs_staging2
SET industry = 'Crypto'
WHERE industry LIKE 'Crypto%';
--  Display all unique country names.
SELECT DISTINCT country
FROM layoffs_staging2
ORDER BY country;
--  Remove any trailing periods (.) from country names.
UPDATE layoffs_staging2
SET country = TRIM(TRAILING '.' FROM country);
-- . Convert the date column from text format to a proper SQL date format.
UPDATE layoffs_staging2
SET `date` = STR_TO_DATE(`date`, '%m/%d/%Y');
--  Change the datatype of the date column to DATE.
ALTER TABLE layoffs_staging2
MODIFY COLUMN `date` DATE;
--  Find all rows where total_laid_off is NULL.
SELECT *
FROM layoffs_staging2
WHERE total_laid_off IS NULL;
--  Find all rows where both total_laid_off and percentage_laid_off are NULL.
SELECT *
FROM layoffs_staging2
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL;
--  Delete rows where both total_laid_off and percentage_laid_off are NULL.
DELETE
FROM layoffs_staging2
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL;
--  Remove the temporary row_num column from the table.
ALTER TABLE layoffs_staging2
DROP COLUMN row_num;