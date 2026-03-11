-- fct_orders.sql
-- Final orders fact table, consumed by Looker and analysts
-- Incremental: only processes new/updated orders since last run

{{
  config(
    materialized='incremental',
    unique_key='order_id',
    partition_by={'field': 'order_date', 'data_type': 'date'},
    cluster_by=['customer_id', 'status']
  )
}}

with orders as (
    select * from {{ ref('int_orders_enriched') }}
    {% if is_incremental() %}
    where ordered_at > (select max(ordered_at) from {{ this }})
    {% endif %}
),

customers as (
    select * from {{ ref('stg_customers') }}
)

select
    o.order_id,
    o.customer_id,
    c.full_name as customer_name,
    c.country as customer_country,
    o.status,
    o.order_date,
    o.ordered_at,
    o.shipped_at,
    o.delivered_at,
    o.shipping_method,
    o.coupon_code,
    o.distinct_products,
    o.total_items,
    o.subtotal_dollars,
    o.total_after_discount,
    o.hours_to_ship,
    o.hours_to_deliver

from orders o
left join customers c on o.customer_id = c.customer_id
