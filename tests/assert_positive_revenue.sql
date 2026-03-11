-- assert_positive_revenue.sql
-- Custom singular test: no order should have negative revenue after discount.
-- This caught a bug once where a 150% discount coupon made it to production.

select
    order_id,
    total_after_discount

from {{ ref('int_orders_enriched') }}
where total_after_discount < 0
