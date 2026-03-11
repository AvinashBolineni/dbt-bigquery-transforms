-- int_orders_enriched.sql
-- Joins orders with line items and products to get order-level totals

with orders as (
    select * from {{ ref('stg_orders') }}
),

order_items as (
    select * from {{ ref('stg_order_items') }}
),

products as (
    select * from {{ ref('stg_products') }}
),

order_totals as (
    select
        oi.order_id,
        count(distinct oi.product_id) as distinct_products,
        sum(oi.quantity) as total_items,
        sum(oi.line_total_dollars) as subtotal_dollars,
        sum(oi.line_total_dollars * (1 - oi.discount_pct / 100.0)) as total_after_discount

    from order_items oi
    group by 1
),

enriched as (
    select
        o.order_id,
        o.customer_id,
        o.status,
        o.ordered_at,
        o.order_date,
        o.shipped_at,
        o.delivered_at,
        o.shipping_method,
        o.coupon_code,
        ot.distinct_products,
        ot.total_items,
        ot.subtotal_dollars,
        ot.total_after_discount,
        timestamp_diff(o.shipped_at, o.ordered_at, hour) as hours_to_ship,
        timestamp_diff(o.delivered_at, o.shipped_at, hour) as hours_to_deliver

    from orders o
    left join order_totals ot on o.order_id = ot.order_id
)

select * from enriched
