-- mart_exec_summary.sql
-- Weekly executive summary used in Monday morning standups
-- Compares current week vs previous week

with weekly as (
    select
        date_trunc(revenue_date, week(monday)) as week_start,
        sum(total_orders) as orders,
        sum(gross_revenue) as revenue,
        sum(unique_customers) as customers,
        avg(avg_order_value) as avg_order_value,
        sum(items_sold) as items_sold

    from {{ ref('fct_daily_revenue') }}
    group by 1
),

with_prev as (
    select
        week_start,
        orders,
        revenue,
        customers,
        avg_order_value,
        items_sold,
        lag(orders) over (order by week_start) as prev_week_orders,
        lag(revenue) over (order by week_start) as prev_week_revenue,
        lag(customers) over (order by week_start) as prev_week_customers

    from weekly
)

select
    week_start,
    orders,
    revenue,
    customers,
    round(avg_order_value, 2) as avg_order_value,
    items_sold,
    round(safe_divide(orders - prev_week_orders, prev_week_orders) * 100, 1) as orders_wow_pct,
    round(safe_divide(revenue - prev_week_revenue, prev_week_revenue) * 100, 1) as revenue_wow_pct,
    round(safe_divide(customers - prev_week_customers, prev_week_customers) * 100, 1) as customers_wow_pct

from with_prev
order by week_start desc
