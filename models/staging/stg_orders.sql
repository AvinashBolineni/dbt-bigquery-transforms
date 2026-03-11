-- stg_orders.sql

with source as (
    select * from {{ source('raw', 'orders') }}
),

cleaned as (
    select
        order_id,
        customer_id,
        lower(trim(status)) as status,
        cast(order_date as timestamp) as ordered_at,
        date(order_date) as order_date,
        cast(shipped_date as timestamp) as shipped_at,
        cast(delivered_date as timestamp) as delivered_at,
        coalesce(shipping_method, 'standard') as shipping_method,
        coalesce(coupon_code, 'none') as coupon_code

    from source
    where order_id is not null
      {% if var('filter_test_orders', true) %}
      and customer_id not like 'test_%'
      {% endif %}
)

select * from cleaned
