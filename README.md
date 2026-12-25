# Student job board application analysis

This project examines 1,200 student job applications from July to September 2026 using PostgreSQL and pgAdmin.

## Project files

| File | Contents |
| --- | --- |
| [Recruitment-report(1).pdf](Recruitment-report%281%29.pdf) | Findings on recruitment sources, shortlisting and employer reply times, with charts and a manager’s note. |
| [Data-cleaning-procedure(1).pdf](Data-cleaning-procedure%281%29.pdf) | How the data was checked and cleaned, including the removal of six duplicate rows. |
| [cleaned_job-board-applications.csv](cleaned_job-board-applications.csv) | The cleaned dataset with one row per application. NULL in the reply time column means no reply was recorded. |
| [data cleaning.sql](data%20cleaning.sql) | SQL for loading the original CSV into Bronze, checking the records and preparing the Silver table. The import requires the original CSV at a local path. |
| [data analysis.sql](data%20analysis.sql) | SQL for comparing hiring sources and shortlisting rates. The paid and unpaid reply comparison is incomplete in this script. The report contains the results. |
