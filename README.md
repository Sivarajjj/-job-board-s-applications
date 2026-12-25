# Student Job Board Application Analysis

I used PostgreSQL and pgAdmin to analyse student job applications submitted between **1 July and 30 September 2026**. I wanted to find out which recruitment sources led to hires, whether completing the application was linked to shortlisting, and how long employers took to respond.

The synthetic dataset contained **1,200 unique applications**, of which **269 were shortlisted** and **64 led to hires**. Each row represents one application. A student could have applied more than once.

[View the charts and manager’s note](Recruitment-report%281%29.pdf) · [Read the cleaning procedure](Data-cleaning-procedure%281%29.pdf)

## How I prepared the data

I created Bronze, Silver and Gold schemas in PostgreSQL. I used Bronze to store the raw records and Silver for the cleaned data. All three analyses read directly from Silver.

1. **Load the CSV.** I loaded 1,206 rows into `bronze.job_board_applications` using `COPY` with `HEADER TRUE`. I ran the table refresh and import in one transaction.
2. **Check for duplicates.** I grouped records by `application_id` and used `HAVING COUNT(*) > 1`. Six IDs appeared twice. All 11 fields matched within each pair, so `SELECT DISTINCT` removed six extra rows.
3. **Check the values.** I reviewed dates, checked text fields for spaces and examined numeric ranges. Monthly stipends ranged from ₹0 to ₹40,000, completed steps from 0 to 4, and recorded reply times from 1 to 32 days.
4. **Standardise labels.** I used `CASE` to group work mode variants into Remote (511), Hybrid (377) and On_site (312). I kept the 15 applications with missing sources under `Unknown`.
5. **Preserve missing replies.** I kept 234 missing reply times as `NULL`. Replacing them with zero would make unanswered applications look like same-day replies.

The final Silver table contained 1,200 rows and 1,200 distinct application IDs.

## What I found

### 1. Which source produced the most hires per 100 applications?

**Referrals had the highest hiring rate**, with 10.74 hires per 100 applications. **Search produced the most hires overall**, with 25 hires from 439 applications.

| Source | Applications | Hires | Hires per 100 applications |
| --- | ---: | ---: | ---: |
| Referral | 121 | 13 | 10.74 |
| Email | 160 | 13 | 8.13 |
| Search | 439 | 25 | 5.69 |
| College | 208 | 7 | 3.37 |
| Social | 257 | 6 | 2.33 |
| Unknown | 15 | 0 | 0.00 |

I calculated hires per 100 applications within each role and source, then used `RANK() OVER (PARTITION BY role_category ORDER BY hire_rate DESC)` to identify the leaders. Referrals ranked first in only two of six categories.

| Role category | Leading source | Hires / applications | Hires per 100 |
| --- | --- | ---: | ---: |
| Data | Search | 6 / 81 | 7.41 |
| Design | Referral | 3 / 13 | 23.08 |
| Finance | Search | 1 / 34 | 2.94 |
| Marketing | Referral | 4 / 18 | 22.22 |
| Operations | College | 3 / 15 | 20.00 |
| Software | Email | 5 / 44 | 11.36 |

Some rankings rest on very few hires. In Finance, one hire put search in first place.

### 2. Were applicants who completed all four steps shortlisted more often?

Yes. I calculated each group’s shortlist rate in a separate common table expression (CTE) and used a `CROSS JOIN` to compare the two single-row results.

| Steps completed | Applications | Shortlisted | Shortlist rate |
| --- | ---: | ---: | ---: |
| All four | 403 | 195 | 48.39% |
| Zero to three | 797 | 74 | 9.28% |

The gap was **39.10 percentage points** using the original counts. The SQL file shows 39.11 because it rounds both rates before subtraction. The report rounds the final difference.

Applicants who completed the form may also have been a closer match for the role. The data cannot establish whether finishing the form caused the higher shortlist rate.

### 3. How quickly did employers reply to paid and unpaid applications?

I classified roles with a positive monthly stipend as paid and those with a zero stipend as unpaid. I averaged reply times only for applications that received a reply. I used all applications in each group to calculate the unanswered share.

| Role type | Applications | Average wait | No recorded reply | Unanswered share |
| --- | ---: | ---: | ---: | ---: |
| Paid | 734 | 3.22 days | 96 | 13.08% |
| Unpaid | 466 | 7.63 days | 138 | 29.61% |

Applicants who heard back about unpaid roles waited **4.41 days longer** on average. The unanswered share was **16.53 percentage points higher** for unpaid roles. Recent applications may still receive replies.

## Recommendation for next month

Test employer reminders for unpaid roles. Randomly split employers into two groups. Send one group a reminder after three days without a response. Give every application a full week, then compare the percentage answered within seven days across the two groups.

## How to reproduce the analysis

The supplied [cleaned CSV](cleaned_job-board-applications.csv) is enough to reproduce the results. The [cleaning script](data%20cleaning.sql) documents the original import and requires the raw CSV at a local path.

1. Open a **new, empty project database** in pgAdmin. In the cleaning script, run the schema creation statements and the `CREATE TABLE IF NOT EXISTS SILVER.job_board_applications` statement.
2. Use pgAdmin’s **Import/Export Data** dialog to import the cleaned CSV into that empty Silver table. Choose CSV, enable the header, use a comma delimiter and set the null string to `NULL`. The cleaned file already contains the transformed rows, so skip the Bronze import and Silver insert.
3. Run the first two questions in [data analysis.sql](data%20analysis.sql). The third query in the shared file ends before its final selection. Run the following equivalent query for the paid and unpaid comparison.

```sql
SELECT
    CASE WHEN stipend_inr_month > 0 THEN 'Paid' ELSE 'Unpaid' END AS role_type,
    COUNT(*) AS total_applications,
    ROUND(AVG(days_to_first_reply), 2) AS avg_reply,
    COUNT(*) FILTER (WHERE days_to_first_reply IS NULL) AS no_response,
    ROUND(100.0 * COUNT(*) FILTER (WHERE days_to_first_reply IS NULL)
          / COUNT(*), 2) AS no_response_percentage
FROM silver.job_board_applications
WHERE stipend_inr_month >= 0
GROUP BY 1
ORDER BY 1;
```

## Tools and contributions

I used PostgreSQL and pgAdmin to clean the data and run the analysis. I changed the grouping from application ID to role type and standardised the paid and unpaid labels. ChatGPT helped me to drafted the documentation and generated the charts with Python and ReportLab.

