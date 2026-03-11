-- fct_daily_revenue.sql
-- Daily revenue aggregation for executive dashboards

{{
  config(
    materialized='incremental',
    unique_key='revenue_date',
    partition_by={'field': 'revenue_date', 'data_type': 'date'}
  )
}}

with orders as (
    select * from {{ ref('fct_orders') }}
    where status not in ('cancelled', 'refunded')
    {% if is_incremental() %}
    and order_date > (select max(revenue_date) from {{ this }})
    {% endif %}
)

select
    order_date as revenue_date,
    count(distinct order_id) as total_orders,
    count(distinct customer_id) as unique_customers,
    sum(total_after_discount) as gross_revenue,
    avg(total_after_discount) as avg_order_value,
    sum(total_items) as items_sold,
    sum(case when coupon_code != 'none' then 1 else 0 end) as coupon_orders,
    round(
        safe_divide(
            sum(case when coupon_code != 'none' then 1 else 0 end),
            count(distinct order_id)
        ) * 100, 2
    ) as coupon_usage_pct

from orders
group by 1
