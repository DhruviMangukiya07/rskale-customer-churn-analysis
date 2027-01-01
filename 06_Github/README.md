# Customer Segmentation, Retention & Churn Analysis

Rskale Internship - Project 2. Analysis of 1,264 customers of a subscription business: Excel Power Query cleaning, SQL Server analysis (database `Rskale_Customer_Analytics`) and a 4-page Power BI dashboard.

**Headline:** 188 of 912 customers with subscription history (20.6%) had churned by 31 Dec 2026. Churn is highest for Professional customers (26.0%) and in months 7-12 of tenure (25%).

> All data is synthetic and provided for training. It is not real company data.

## Folder structure

| Folder | Contents |
| --- | --- |
| `00_Raw` | Original raw CSV files (never changed) |
| `01_Power_Query` | `Rskale_Project2_Working.xlsx` (Power Query steps) and `Rskale_Project2_Raw_Datasets_and_Work_Templates.xlsx` (data quality log, cleaning rules, schema, query tracker, Power BI QA, checklist) |
| `02_Cleaned Exports` | `Clean_Customers.csv`, `Clean_Subscriptions.csv`, `Clean_Customer_Activity.csv`, `Clean_Support_Tickets.csv` |
| `03_SQL` | `01_Schema_and_Load.sql`, `02_Queries.sql` |
| `04_Power BI` | `powerbi.pbix` |
| `05_Insights` | Customer insights report (PDF) |
| `06_Github` | This README and the data dictionary |

## Method

1. **Clean** in Excel Power Query (27 issues logged): 1,264 customers, 1,675 subscriptions, 10,787 activity records and 1,665 tickets remain. Invalid values were set to null, not guessed. Exact duplicates and 3 orphan Customer_IDs were removed.
2. **Load** into SQL Server with `01_Schema_and_Load.sql`: create the 4 tables, import each cleaned CSV into a temporary table, copy into the final tables with `TRY_CAST`, then drop the temporary tables.
3. **Analyse** with `02_Queries.sql`: validation queries V01-V03 and 14 analysis queries (Q01-Q14) including window functions, and the churn rule.
4. **Report** in Power BI (4 pages: Customer Overview, Retention & Churn, Engagement & Usage, Customer Support). Power BI reads the 4 cleaned tables and the view `vw_Customer_Churn`.

To rerun: run `01_Schema_and_Load.sql`, then `02_Queries.sql` (run the view block on its own). In Power Query, change the source path to your `00_Raw` folder to refresh.

## Churn rule (same in SQL and Power BI)

Customer_Status is not trusted; churn is decided from subscription dates on the analysis date **2026-12-31**. The observation window runs from each customer's first subscription Start_Date to that date.

- A subscription is **live** if End_Date is blank and status is Active, or End_Date is after 2026-12-31.
- **Retained:** at least one live subscription (682)
- **Paused:** none live, but has a Paused subscription (42)
- **Churned:** has subscriptions, none live, none paused (188)
- **Unknown:** no subscription history (352); left out of the churn rate

Churn rate = Churned / (Retained + Churned + Paused) = 188 / 912 = **20.6%**.

`vw_Customer_Churn` is a view built only on the 4 cleaned tables. It holds the churn rule so SQL and Power BI use one definition. It does no extra cleaning.

## Main findings

1. Overall churn is 20.6%.
2. The supplied Customer_Status is unreliable: of 264 customers labelled Churned, only 45 are churned by the rule.
3. Professional customers churn most (26.0%) against Business (17.0%).
4. Churn is 25% in months 7-12 and 13% in the first 6 months.
5. Organic customers churn 24.2% against 18.4% for Referral.
6. Usage is the same for churned and retained customers (263 minutes). Average ticket resolution is 9.22 days and the average rating is 2.97 of 5.

These are patterns, not proven causes. Full report: `05_Insights`.

## Limitations

The data is synthetic. 352 customers have no subscription history and are excluded from the churn rate. 94 subscriptions have an end date after 31 Dec 2026 and are treated as still running.

## AI disclosure

Used AI for guidance and hints; all cleaning was done by me in Excel Power Query. The SQL queries and DAX measures were drafted with AI help, AI suggested the dashboard page plan, and the first draft of the insights report was written with AI. I built the dashboard myself in Power BI, ran and checked everything, and can explain each part.
