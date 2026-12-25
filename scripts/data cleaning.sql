--CREATE SCHEMAS
CREATE SCHEMA IF NOT EXISTS bronze;
CREATE SCHEMA IF NOT EXISTS silver;
CREATE SCHEMA IF NOT EXISTS gold;

--CREATING BRONZE TABLE
CREATE TABLE IF NOT EXISTS BRONZE.job_board_applications(application_id VARCHAR(20),applied_on DATE,role_category VARCHAR(50),
work_mode VARCHAR(50),stipend_inr_month INT ,source VARCHAR(50), steps_done INT,shortlisted VARCHAR(50),
interviewed VARCHAR(50),hired VARCHAR(50),days_to_first_reply INT
);

--INSERTING VALUES INTO BRONZE.job_board_applications
BEGIN;

TRUNCATE TABLE bronze.job_board_applications;

copy BRONZE.job_board_applications FROM 'D:\Data engineer journey\Data Engineering Career Prep\Data Engineer project\project 2\job-board-applications.csv' 
WITH (FORMAT CSV, HEADER TRUE, DELIMITER ',');

COMMIT;

--CREATING SILVER TABLE

CREATE TABLE IF NOT EXISTS SILVER.job_board_applications(application_id VARCHAR(20),applied_on DATE,role_category VARCHAR(50),
work_mode VARCHAR(50),stipend_inr_month INT ,source VARCHAR(50), steps_done INT,shortlisted VARCHAR(50),
interviewed VARCHAR(50),hired VARCHAR(50),days_to_first_reply INT
);

--check duplicates ROWS AND CHECKING SPACES 
SELECT *
FROM bronze.job_board_applications
WHERE application_id IN (
    SELECT application_id
    FROM bronze.job_board_applications
    GROUP BY application_id
    HAVING COUNT(*) > 1
);

SELECT *
FROM recruitment.job_board_applications
WHERE APPLICATION_ID !=TRIM(APPLICATION_ID);


--CHECK DATE IS VALID
--1.VERIFIED THE DATE HAS NULL OR NOT
--2.CHECKED AND FUTURE DATE APPEARS
--3.Dates outside the expected business range
SELECT 
applied_on
FROM BRONZE.job_board_applications
WHERE applied_on IS NULL OR  applied_on > CURRENT_DATE;

SELECT 
MIN(applied_on) AS START_DATE,
MAX(applied_on) AS END_DATE 
FROM BRONZE.job_board_applications;

--CHECK THE VALUES ARE GENERALISED AND ANY SPACES
SELECT 
ROLE_CATEGORY
FROM BRONZE.job_board_applications
GROUP BY ROLE_CATEGORY;

SELECT 
ROLE_CATEGORY
FROM BRONZE.job_board_applications
WHERE ROLE_CATEGORY != TRIM(ROLE_CATEGORY);


----CHECK THE VALUES ARE GENERALISED AND ANY SPACES
SELECT 
WORK_MODE
FROM BRONZE.job_board_applications
GROUP BY WORK_MODE;

SELECT 
WORK_MODE
FROM BRONZE.job_board_applications
WHERE WORK_MODE != TRIM(WORK_MODE);

--CHECK stipend_inr_month IS VALID
--1.VERIFIED THE stipend_inr_month HAS NULL OR NOT
--2.HAS ANY NEGATIVE VALUE 
--3.UNUSUAL STIPEND
SELECT 
stipend_inr_month
FROM BRONZE.job_board_applications
WHERE stipend_inr_month IS NULL OR stipend_inr_month <0;

SELECT 
MAX(stipend_inr_month) AS max_stipend,
ROUND(AVG(stipend_inr_month),2) AS avg_stipend
FROM BRONZE.job_board_applications;

----CHECK THE VALUES ARE GENERALISED AND ANY SPACES
SELECT 
source
FROM BRONZE.job_board_applications
GROUP BY source;

SELECT 
source
FROM BRONZE.job_board_applications
WHERE source != TRIM(source);

--CHECK steps_done IS VALID
--1.VERIFIED THE steps_done HAS NULL OR NOT
--2.HAS ANY NEGATIVE VALUE 
--3.UNUSUAL STEP DONE
SELECT 
steps_done
FROM BRONZE.job_board_applications
WHERE steps_done IS NULL OR steps_done <0;

SELECT 
MAX(steps_done) AS MAX
FROM BRONZE.job_board_applications;

--CHECK THE VALUES ARE GENERALISED AND ANY SPACES(shortlisted,interviewed,hired,
SELECT 
hired
FROM BRONZE.job_board_applications
GROUP BY hired;

SELECT 
hired
FROM BRONZE.job_board_applications
WHERE hired != TRIM(hired);

--CHECK days_to_first_reply IS VALID
--1.VERIFIED THE days_to_first_reply HAS NULL OR NOT
--2.HAS ANY NEGATIVE VALUE 
--3.UNUSUAL STEP DONE
SELECT 
days_to_first_reply
FROM BRONZE.job_board_applications
WHERE days_to_first_reply IS NULL OR days_to_first_reply <0;

SELECT 
MAX(days_to_first_reply) AS MAX
FROM BRONZE.job_board_applications;

INSERT INTO SILVER.job_board_applications(
SELECT DISTINCT(application_id),
applied_on,
role_category,
CASE
	WHEN work_mode IN('hybrid','Hybrid') THEN 'Hybrid'
	WHEN work_mode IN('remote','Remote') THEN 'Remote'
	WHEN work_mode IN('On-site','on_site') THEN 'On_site'
END AS work_mode, 	
stipend_inr_month,
CASE
	WHEN source IS NULL THEN 'Unknown'
	ELSE source
END AS source,
steps_done,
shortlisted,
interviewed,
hired,
days_to_first_reply
FROM BRONZE.job_board_applications
);

SELECT * FROM SILVER.job_board_applications