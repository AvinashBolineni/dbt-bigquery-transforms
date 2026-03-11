-- stg_order_items.sql

with source as (
    select * from {{ source('raw', 'order_items') }}
),

cleaned as (
    select
        order_item_id,
        order_id,
        product_id,
        quantity,
        {{ cents_to_dollars('unit_price_cents') }} as unit_price_dollars,
        {{ cents_to_dollars('unit_price_cents') }} * quantity as line_total_dollars,
        coalesce(discount_pct, 0) as discount_pct

    from source
    where order_item_id is not null
      and quantity > 0
)

select * from cleaned
