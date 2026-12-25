# Student job board application analysis

This PostgreSQL project examines **1,200 student job applications** submitted from 1 July to 30 September 2026. It compares recruitment sources, shortlisting rates and employer response times using a synthetic dataset. Each row represents one application. A person may have applied more than once.

[Read the report and manager’s note](Recruitment-report.pdf) · [View the cleaning procedure](Data-cleaning-procedure.pdf)

## Findings

### 1. Which source brings the most hires per 100 applications?

**Referrals led overall** with 13 hires from 121 applications, or **10.74 hires per 100**. Search brought in the most hires by volume, with 25 from 439 applications. Referrals led in only two of the six role categories.

| Role category | Leading source | Hires | Applications from that source | Hires per 100 |
| --- | --- | ---: | ---: | ---: |
| Data | Search | 6 | 81 | 7.41 |
| Design | Referral | 3 | 13 | 23.08 |
| Finance | Search | 1 | 34 | 2.94 |
| Marketing | Referral | 4 | 18 | 22.22 |
| Operations | College | 3 | 15 | 20.00 |
| Software | Email | 5 | 44 | 11.36 |

The query ranks sources within each category using `RANK()` before rounding. Small groups make some rankings uncertain. In Finance, a single hire put search first.

### 2. How does completing all four steps relate to shortlisting?

| Steps completed | Applications | Shortlisted | Shortlist rate |
| --- | ---: | ---: | ---: |
| All four | 403 | 195 | 48.39% |
| Zero to three | 797 | 74 | 9.28% |

The gap was **39.10 percentage points**, calculated from the original counts before rounding. Applicants who finished may also have been a better match for the roles. These results alone cannot establish whether completing the form caused the difference.

### 3. How quickly do employers respond?

| Role type | Applications | Average wait for a reply | Median wait | No recorded reply | Share unanswered |
| --- | ---: | ---: | ---: | ---: | ---: |
| Paid | 734 | 3.22 days | 3 days | 96 | 13.08% |
| Unpaid | 466 | 7.63 days | 7 days | 138 | 29.61% |

For unpaid roles, applicants waited **4.41 days longer** on average and the unanswered share was **16.53 percentage points higher**. A positive monthly stipend counts as paid and zero counts as unpaid. Wait times include only recorded replies. The unanswered share uses all applications in each group. Some recent applications may still receive a reply.

**Recommendation for next month.** Randomly assign employers offering unpaid roles to two groups. Send one group a reminder after three days without a reply. Compare the share of applications answered within seven days, giving every application a full week of follow-up.

## Data preparation

The original pgAdmin workflow loads raw records into `bronze.job_board_applications` and writes cleaned records to `silver.job_board_applications`. The analysis reads from Silver. The standalone script reproduces these steps in temporary tables named `raw_apps` and `apps`.

1. Load the CSV with its header and check the application dates, IDs, stipends, completed steps and reply times.
2. Remove six exact duplicate rows. Verify that all 1,200 remaining application IDs are unique.
3. Standardise the spelling and capitalisation of work modes. Keep the 15 applications with missing sources under `Unknown`.
4. Preserve 234 blank reply times as SQL `NULL`. Treating them as zero would incorrectly count them as same-day replies.

## Run the analysis

Use **PostgreSQL 18** with the **psql** command-line client and a database account that can create temporary tables. The queries use the supplied CSV and require no external data.

1. Extract the project ZIP. If you are using the original project folder, extract `Recruitment-submission.zip` first.
2. Open a terminal in the folder containing both `analysis.sql` and `job-board-applications.csv`.
3. Run the command below. Replace the username after `-U` and the database name after `-d` if needed.

```sh
psql -X -U postgres -d postgres -f analysis.sql
```

Use psql because the script imports the local CSV with `\copy`. The pgAdmin Query Tool does not interpret that command. Temporary tables disappear when the session ends, so rerunning the script leaves your existing Bronze and Silver tables untouched.

**Check your results.** Expect 1,206 raw rows, 1,200 unique applications, 269 shortlists, 64 hires and 234 applications without a recorded reply. The script prints overall source rates, category leaders, shortlisting rates and reply statistics.

## Tools and contributions

The project used PostgreSQL and pgAdmin for data cleaning and analysis. I adjusted the grouping to compare paid and unpaid roles and standardised the labels used in the join. ChatGPT helped troubleshoot the queries, prepared the standalone SQL script, checked the results against the CSV and drafted the documentation. It generated the charts with Python and ReportLab.
