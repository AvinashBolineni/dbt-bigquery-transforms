-- int_customer_lifetime.sql
-- Aggregate order history per customer for lifetime metrics

with orders as (
    select * from {{ ref('int_orders_enriched') }}
    where status not in ('cancelled', 'refunded')
),

customer_metrics as (
    select
        customer_id,
        count(distinct order_id) as total_orders,
        sum(total_after_discount) as lifetime_revenue,
        avg(total_after_discount) as avg_order_value,
        min(order_date) as first_order_date,
        max(order_date) as last_order_date,
        date_diff(max(order_date), min(order_date), day) as customer_tenure_days,

        -- Recency: days since last order
        date_diff(current_date(), max(order_date), day) as days_since_last_order,

        -- Frequency bucket
        case
            when count(distinct order_id) = 1 then 'one_time'
            when count(distinct order_id) between 2 and 3 then 'repeat'
            when count(distinct order_id) between 4 and 10 then 'loyal'
            else 'power_buyer'
        end as frequency_segment

    from orders
    group by 1
)

select * from customer_metrics
