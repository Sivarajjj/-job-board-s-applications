--1.Which source brings the most hires per 100 applications? Does the answer hold for each role category?
--2.Are applicants who finish all 4 steps shortlisted more often than those who do not? By how much?
--3.How fast do applicants hear back from paid roles compared with unpaid roles, and what share never hear back? Is the gap big enough to act on?


SELECT * FROM SILVER.job_board_applications;


--1.Which source brings the most hires per 100 applications?
SELECT
    source,
    ROUND(
        SUM(CASE WHEN hired = 'yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*),
        2
    ) AS hire_rate
FROM silver.job_board_applications
GROUP BY source
ORDER BY hire_rate DESC;

--Does the answer hold for each role category?
WITH source_performance AS (
    SELECT
        role_category,
        source,
        COUNT(*) AS total_applications,
        SUM(CASE WHEN hired = 'yes' THEN 1 ELSE 0 END) AS total_hires,
        SUM(CASE WHEN hired = 'yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS hire_rate
    FROM silver.job_board_applications
    GROUP BY role_category, source
),
ranked_source AS (
    SELECT *,
        RANK() OVER (
            PARTITION BY role_category
            ORDER BY hire_rate DESC
        ) AS source_rank
    FROM source_performance
)
SELECT
    role_category,
    source,
    total_applications,
    total_hires,
    ROUND(hire_rate, 2) AS hire_rate,
    source_rank
FROM ranked_source
WHERE source_rank = 1
ORDER BY role_category;

--2.Are applicants who finish all 4 steps shortlisted more often than those who do not? By how much?
WITH CTE_1 AS(
	SELECT 
		COUNT(*)AS TOTAL_COMPLETED,
		SUM(CASE 
			WHEN steps_done = 4 and shortlisted = 'yes' THEN 1
			ELSE 0
		END )  AS BY_4_SHORTLISTED
	FROM SILVER.job_board_applications
    WHERE steps_done = 4
),
CTE_2 AS(
	SELECT 
		COUNT(*)AS NOT_TOTAL_COMPLETED,
		SUM(CASE 
			WHEN steps_done != 4 and shortlisted = 'yes' THEN 1
			ELSE 0
		END )  AS NOT_BY_4_SHORTLISTED
	FROM SILVER.job_board_applications
    WHERE steps_done != 4
),
CTE_3 AS(
SELECT 
	ROUND(A.BY_4_SHORTLISTED*100.0/NULLIF(A.TOTAL_COMPLETED,0),2) AS COMPLETED_STEPS,
	ROUND(B.NOT_BY_4_SHORTLISTED*100.0/NULLIF(B.NOT_TOTAL_COMPLETED,0),2) AS NOT_COMPLETED_STEPS
FROM CTE_1 AS A
CROSS JOIN CTE_2 AS B
)

SELECT 
COMPLETED_STEPS,
NOT_COMPLETED_STEPS,
COMPLETED_STEPS - NOT_COMPLETED_STEPS AS DIFFERENCE_PP
FROM CTE_3;

--3.How fast do applicants hear back from paid roles compared with unpaid roles, and what share never hear back? 
--Is the gap big enough to act on?

WITH CTES_1 AS(
SELECT 
CASE
	WHEN STIPEND_INR_MONTH >0 THEN 'paid'
	WHEN STIPEND_INR_MONTH =0 THEN 'Unpaid'
END AS ROLE_TYPE,	
ROUND(AVG(DAYS_TO_FIRST_REPLY),2) AS AVG_REPLY
FROM SILVER.job_board_applications
WHERE STIPEND_INR_MONTH IS NOT NULL
GROUP BY ROLE_TYPE;
),
CTES_2 AS(
SELECT 
    CASE
        WHEN STIPEND_INR_MONTH > 0 THEN 'Paid'
        WHEN STIPEND_INR_MONTH = 0 THEN 'Unpaid'
    END AS ROLE_TYPE,
    COUNT(*) AS TOTAL_APPLICATIONS,    
    SUM(CASE
        WHEN DAYS_TO_FIRST_REPLY IS NULL THEN 1
        ELSE 0
    END) AS NO_RESPONSE,    
    ROUND(SUM(CASE
					WHEN DAYS_TO_FIRST_REPLY IS NULL THEN 1
					ELSE 0
			  END) * 100.0 / COUNT(*), 2) AS NO_RESPONSE_PERCENTAGE
FROM SILVER.job_board_applications
WHERE STIPEND_INR_MONTH >= 0
GROUP BY ROLE_TYPE;
)


