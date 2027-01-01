-- rskale project 2: customer churn analysis | database: rskale_customer_analytics
-- churn rule (analysis date 2026-12-31):
--   live subscription = (end_date blank and status active) or end_date after 2026-12-31
--   retained = has a live subscription | paused = none live but has a paused one
--   churned = has subscriptions, none live, none paused | unknown = no subscription history

use rskale_customer_analytics;

-- v01: row counts
select count(*) from dim_customers;
select count(*) from fact_subscriptions;
select count(*) from fact_customer_activity;
select count(*) from fact_support_tickets;

-- v02: orphan customer_ids
select 'subscriptions' as table_name,
       count(*) as orphans
from fact_subscriptions f
left join dim_customers c
  on f.customer_id = c.customer_id
where c.customer_id is null
union all
select 'activity',
       count(*)
from fact_customer_activity f
left join dim_customers c
  on f.customer_id = c.customer_id
where c.customer_id is null
union all
select 'tickets',
       count(*)
from fact_support_tickets f
left join dim_customers c
  on f.customer_id = c.customer_id
where c.customer_id is null;

-- v03: date coverage
select 'signup_date' as column_name, min(signup_date) as min_date, max(signup_date) as max_date from dim_customers
union all
select 'start_date', min(start_date), max(start_date) from fact_subscriptions
union all
select 'end_date', min(end_date), max(end_date) from fact_subscriptions
union all
select 'activity_month', min(activity_month), max(activity_month) from fact_customer_activity
union all
select 'opened_date', min(opened_date), max(opened_date) from fact_support_tickets
union all
select 'resolved_date', min(resolved_date), max(resolved_date) from fact_support_tickets;

-- view: churn rule (run this block alone)
create or alter view vw_customer_churn as
with sub as (
    select customer_id,
           min(start_date) as first_start,
           max(case when (end_date is null and subscription_status = 'Active')
                      or end_date > '2026-12-31' then 1 else 0 end) as has_live,
           max(case when subscription_status = 'Paused' then 1 else 0 end) as has_paused
    from fact_subscriptions
    group by customer_id
)
select c.customer_id,
       c.age,
       c.region,
       c.customer_segment,
       c.subscription_plan,
       c.acquisition_channel,
       c.customer_status,
       c.signup_date,
       c.tenure_months,
       s.first_start,
       case
           when s.customer_id is null then 'Unknown'
           when s.has_live = 1 then 'Retained'
           when s.has_paused = 1 then 'Paused'
           else 'Churned'
       end as churn_group
from dim_customers c
left join sub s
  on c.customer_id = s.customer_id;

-- q01: customers in each churn group
select churn_group,
       count(*) as customers
from vw_customer_churn
group by churn_group
order by customers desc;

-- q02: overall churn rate (unknown excluded)
select sum(case when churn_group = 'Churned' then 1 else 0 end) as churned,
       count(*) as customers_with_history,
       round(sum(case when churn_group = 'Churned' then 1 else 0 end) * 100.0 / count(*), 2) as churn_rate_pct
from vw_customer_churn
where churn_group <> 'Unknown';

-- q03: supplied status vs churn rule
select customer_status as supplied_label,
       churn_group as rule_result,
       count(*) as customers
from vw_customer_churn
group by customer_status, churn_group
order by customer_status, churn_group;

-- q04: churn rate by segment
select customer_segment,
       count(*) as customers,
       round(sum(case when churn_group = 'Churned' then 1 else 0 end) * 100.0 / count(*), 2) as churn_rate_pct
from vw_customer_churn
where churn_group <> 'Unknown'
group by customer_segment
order by churn_rate_pct desc;

-- q05: churn rate by acquisition channel
select acquisition_channel,
       count(*) as customers,
       round(sum(case when churn_group = 'Churned' then 1 else 0 end) * 100.0 / count(*), 2) as churn_rate_pct
from vw_customer_churn
where churn_group <> 'Unknown'
group by acquisition_channel
order by churn_rate_pct desc;

-- q06: churn rate by tenure bucket
select case
           when tenure_months is null then 'Unknown'
           when tenure_months <= 6 then '0-6 months'
           when tenure_months <= 12 then '7-12 months'
           when tenure_months <= 24 then '13-24 months'
           else '25+ months'
       end as tenure_bucket,
       count(*) as customers,
       round(sum(case when churn_group = 'Churned' then 1 else 0 end) * 100.0 / count(*), 2) as churn_rate_pct
from vw_customer_churn
where churn_group <> 'Unknown'
group by case
           when tenure_months is null then 'Unknown'
           when tenure_months <= 6 then '0-6 months'
           when tenure_months <= 12 then '7-12 months'
           when tenure_months <= 24 then '13-24 months'
           else '25+ months'
         end
order by churn_rate_pct desc;

-- q07: monthly new customers, running total (window)
with monthly as (
    select datefromparts(year(signup_date), month(signup_date), 1) as signup_month,
           count(*) as new_customers
    from dim_customers
    where signup_date is not null
    group by datefromparts(year(signup_date), month(signup_date), 1)
)
select signup_month,
       new_customers,
       sum(new_customers) over (order by signup_month) as running_total
from monthly
order by signup_month;

-- q08: rank segments by churn rate (window)
with seg as (
    select customer_segment,
           count(*) as customers,
           sum(case when churn_group = 'Churned' then 1 else 0 end) * 100.0 / count(*) as churn_rate_pct
    from vw_customer_churn
    where churn_group <> 'Unknown'
    group by customer_segment
)
select customer_segment,
       customers,
       round(churn_rate_pct, 2) as churn_rate_pct,
       rank() over (order by churn_rate_pct desc) as churn_rank
from seg;

-- q09: average usage by churn group
with per_customer as (
    select customer_id,
           avg(login_sessions * 1.0) as avg_sessions,
           avg(feature_uses * 1.0) as avg_feature_uses,
           avg(usage_minutes) as avg_minutes
    from fact_customer_activity
    group by customer_id
)
select v.churn_group,
       count(*) as customers,
       round(avg(p.avg_sessions), 2) as avg_sessions,
       round(avg(p.avg_feature_uses), 2) as avg_feature_uses,
       round(avg(p.avg_minutes), 2) as avg_usage_minutes
from vw_customer_churn v
join per_customer p
  on v.customer_id = p.customer_id
group by v.churn_group
order by v.churn_group;

-- q10: month-over-month usage change (window)
with monthly as (
    select activity_month,
           sum(usage_minutes) as total_minutes
    from fact_customer_activity
    where activity_month is not null
    group by activity_month
)
select activity_month,
       total_minutes,
       lag(total_minutes) over (order by activity_month) as previous_month,
       round((total_minutes - lag(total_minutes) over (order by activity_month)) * 100.0 /
             nullif(lag(total_minutes) over (order by activity_month), 0), 2) as pct_change
from monthly
order by activity_month;

-- q11: tickets, resolution days, rating by issue category
select issue_category,
       count(*) as total_tickets,
       avg(ticket_resolution_days * 1.0) as avg_resolution_days,
       avg(satisfaction_rating) as avg_rating
from fact_support_tickets
group by issue_category
order by total_tickets desc;

-- q12: tickets per customer by churn group
with t as (
    select customer_id,
           count(*) as tickets
    from fact_support_tickets
    group by customer_id
)
select v.churn_group,
       count(*) as customers,
       round(avg(isnull(t.tickets, 0) * 1.0), 2) as avg_tickets_per_customer
from vw_customer_churn v
left join t
  on v.customer_id = t.customer_id
group by v.churn_group
order by v.churn_group;

-- q13: live subscription fee by plan and billing cycle
select plan_name,
       billing_cycle,
       count(*) as subscriptions,
       sum(subscription_fee) as total_fee
from fact_subscriptions
where (end_date is null and subscription_status = 'Active')
   or end_date > '2026-12-31'
group by plan_name, billing_cycle
order by plan_name, billing_cycle;

-- q14: top 3 customers by usage in each segment (window)
with per_customer as (
    select v.customer_id,
           v.customer_segment,
           v.churn_group,
           avg(a.usage_minutes) as avg_minutes
    from vw_customer_churn v
    join fact_customer_activity a
      on v.customer_id = a.customer_id
    group by v.customer_id, v.customer_segment, v.churn_group
), ranked as (
    select *,
           row_number() over (partition by customer_segment order by avg_minutes desc) as rank_in_segment
    from per_customer
)
select customer_segment,
       customer_id,
       churn_group,
       round(avg_minutes, 2) as avg_minutes,
       rank_in_segment
from ranked
where rank_in_segment <= 3
order by customer_segment, rank_in_segment;

-- check: customer count
select count(*) from vw_customer_churn;

-- check: power bi reconciliation numbers
select round(avg(usage_minutes), 2) from fact_customer_activity;
select count(*) as total_tickets,
       round(avg(ticket_resolution_days * 1.0), 2) as avg_resolution_days,
       round(avg(satisfaction_rating), 2) as avg_rating
from fact_support_tickets;

-- queries drafted with AI help; I ran, checked and can explain them.