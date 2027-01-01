# Data Dictionary - Project 2: Customer Segmentation, Retention & Churn Analysis

## Source fields

| Table | Column | Meaning | Expected type / rule |
| --- | --- | --- | --- |
| Customers | Customer_ID | Unique customer identifier | Text; unique after duplicate review |
| Customers | Age | Customer age | Whole number; plausible adult range; investigate anomalies |
| Customers | Signup_Date | Customer registration date | Valid date |
| Customers | Monthly_Fee | Current monthly fee | Decimal currency; positive |
| Customers | Customer_Status | Supplied current status | Active / Churned / Paused; validate against subscription history |
| Subscriptions | Subscription_ID | Subscription record identifier | Text; unique after duplicate review |
| Subscriptions | Customer_ID | Customer link | Must match Customers.Customer_ID |
| Subscriptions | Start_Date / End_Date | Subscription period | Valid dates; end date >= start date |
| Subscriptions | Subscription_Fee | Fee charged for subscription period | Positive decimal |
| Customer Activity | Activity_ID | Usage record identifier | Text; unique after duplicate review |
| Customer Activity | Activity_Month | Month of usage record | Valid month/date |
| Customer Activity | Login_Sessions | Monthly login sessions | Non-negative whole number |
| Customer Activity | Feature_Uses | Monthly feature usage count | Non-negative whole number |
| Customer Activity | Usage_Minutes | Monthly usage minutes | Non-negative decimal |
| Support Tickets | Ticket_ID | Support case identifier | Text; unique after duplicate review |
| Support Tickets | Opened_Date / Resolved_Date | Ticket dates | Valid dates; resolution should not precede opening |
| Support Tickets | Satisfaction_Rating | Customer satisfaction score | 1–5 or missing |
| All tables | Customer_ID | Customer join key | No orphan keys after resolution |

## Columns and objects added

| Name | Where | Meaning | Rule |
| --- | --- | --- | --- |
| Tenure_Months | Clean_Customers / Dim_Customers | Full months from Signup_Date to the analysis date | Analysis date 2026-12-31; blank if Signup_Date is blank |
| Ticket_Resolution_Days | Clean_Support_Tickets / Fact_Support_Tickets | Days taken to resolve a ticket | Resolved_Date - Opened_Date; blank if either date is blank |
| Churn_Group | View `vw_Customer_Churn` | Retained, Churned, Paused or Unknown | See the churn rule in the README |
| Tenure_Bucket | Power BI (on the view) | 0-6, 7-12, 13-24, 25+ months | Based on Tenure_Months |
