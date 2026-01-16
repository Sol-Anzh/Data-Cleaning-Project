-- 1. Remove duplicates
-- 2. Standardize the data
-- 3. Null values
-- 4. Remove any columns



-- COPY ALL OF THE DATA FROM THE RAW TABLE  
INSERT layoffs_staging
SELECT *
FROM layoffs;


-- CHECK IF THE TABLE WAS SUCCESSFULLY COPIED
SELECT *
FROM layoffs_staging;
 
 
-- Remove duplicates
-- IDENTIFY IF THERE ARE DUPLICATES
SELECT *,
ROW_NUMBER() OVER (
PARTITION BY company, industry, total_laid_off, percentage_laid_off, `date`
ORDER BY company ASC) AS row_num
FROM layoffs_staging;


-- SHOWS THE ROWS WITH DUPLICATES
WITH duplicate_cte AS
(
SELECT *,
ROW_NUMBER() OVER (
PARTITION BY company, location, industry, total_laid_off, percentage_laid_off, 
`date`, stage, country, funds_raised_millions) AS row_num
FROM layoffs_staging
)
SELECT *
FROM duplicate_cte
WHERE row_num > 1;


-- CHECK A COMPANY WITH DUPLICATES
SELECT *
FROM layoffs_staging
WHERE company = 'Casper';


-- CREATE A NEW TABLE WITH THE SAME DATA FOR ROW DELETION
CREATE TABLE `layoffs_staging2` (
  `company` text,
  `location` text,
  `industry` text,
  `total_laid_off` int DEFAULT NULL,
  `percentage_laid_off` text,
  `date` text,
  `stage` text,
  `country` text,
  `funds_raised_millions` int DEFAULT NULL,
  `row_num` INT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


-- CHECK IF THE TABLE IS CREATED
SELECT *
FROM layoffs_staging2;


-- INSERT DATA INTO THE layoffs_staging2 TABLE
INSERT INTO layoffs_staging2
SELECT *,
ROW_NUMBER() OVER (
PARTITION BY company, location, industry, total_laid_off, percentage_laid_off, 
`date`, stage, country, funds_raised_millions) AS row_num
FROM layoffs_staging;


-- DELETE THE DUPLICATE ROWS
DELETE
FROM layoffs_staging2
WHERE row_num > 1;


-- CHECK IF THERE ARE NO MORE DUPLICATES
SELECT *
FROM layoffs_staging2;




-- Standardizing Data
-- DELETE THE WHITE SPACES
SELECT company, TRIM(company) 
FROM layoffs_staging2;


-- REPLACE THE company WITH THE STANDARDIZED VERSION
UPDATE layoffs_staging2
SET company = TRIM(company);


-- CHECK ALL THE UNIQUE ITEMS IN industry
SELECT DISTINCT industry
FROM layoffs_staging2;


-- -- REPLACE THE industry WITH THE STANDARDIZED VERSION
UPDATE layoffs_staging2
SET industry = 'Crypto'
WHERE industry LIKE 'Crypto%';


-- REMOVE THE EXTRA '.' FROM THE country NAME
SELECT DISTINCT country, TRIM(TRAILING '.' FROM country)
FROM layoffs_staging2
ORDER BY 1;


-- REPLACE THE country WITH THE STANDARDIZED VERSION
UPDATE layoffs_staging2
SET country = TRIM(TRAILING '.' FROM country)
WHERE country LIKE 'United States%';


-- CHECK THE date COLUMN
SELECT `date`
FROM layoffs_staging2;


-- UPDATE THE DATA TYPE OF THE date AND CHANGE THE FORMAT
UPDATE layoffs_staging2
SET `date` = STR_TO_DATE(`date`, '%Y-%m-%d');


-- REPLACE THE date WITH THE STANDARDIZED VERSION
ALTER TABLE layoffs_staging2
MODIFY COLUMN `date` DATE;




-- Null values
-- CHECK FOR NULL VALUES
SELECT *
FROM layoffs_staging2
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL;


-- SET THE BLANK industry ROWS AS NULL
UPDATE layoffs_staging2
SET industry = NULL
WHERE TRIM(industry) = '';


-- CHECK IF THERE ARE STILL BLANK ROWS
SELECT *
FROM layoffs_staging2
WHERE industry IS NULL
OR industry = '';


-- COMPARE THE NULL AND NOT NULL VALUES FROM TWO TABLES
SELECT *
FROM layoffs_staging2 t1
JOIN layoffs_staging2 t2
	ON t1.company = t2.company
WHERE (t1.industry IS NULL OR t1.industry = '')
AND t2.industry IS NOT NULL;


-- FILL THE VALUES FROM THE NON NULL COLUMNS FROM THE TABLE 2 TO THE NULL VALUES IN TABLE 1
UPDATE layoffs_staging2 t1
JOIN layoffs_staging2 t2
	ON t1.company = t2.company
SET t1.industry = t2.industry
WHERE t1.industry IS NULL 
AND t2.industry IS NOT NULL;


-- CHECK IF THE industry COLUMN DOESN'T HAVE NULL VALUES ANYMORE
SELECT *
FROM layoffs_staging2 t1
JOIN layoffs_staging2 t2;




-- Remove columns (if necessary or cannot be used for visualizations)
-- CHECK THE NULL VALUES OF total_laid_off AND percentage_laid_off COLUMNS
SELECT *
FROM layoffs_staging2
WHERE total_laid_off IS NULL 
AND percentage_laid_off IS NULL;


-- REMOVE THE NULLS
DELETE
FROM layoffs_staging2
WHERE total_laid_off IS NULL 
AND percentage_laid_off IS NULL;


-- CHECK IF THE NULLS ARE DELETED
SELECT *
FROM layoffs_staging2;
