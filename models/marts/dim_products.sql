-- dim_products.sql

with products as (
    select * from {{ ref('stg_products') }}
),

product_sales as (
    select
        product_id,
        sum(quantity) as total_units_sold,
        sum(line_total_dollars) as total_revenue

    from {{ ref('stg_order_items') }}
    group by 1
)

select
    p.product_id,
    p.product_name,
    p.category,
    p.subcategory,
    p.price_dollars,
    p.is_active,
    p.created_at,
    coalesce(ps.total_units_sold, 0) as total_units_sold,
    coalesce(ps.total_revenue, 0) as total_revenue

from products p
left join product_sales ps on p.product_id = ps.product_id
