-- stg_products.sql

with source as (
    select * from {{ source('raw', 'products') }}
),

cleaned as (
    select
        product_id,
        trim(product_name) as product_name,
        trim(category) as category,
        trim(subcategory) as subcategory,
        {{ cents_to_dollars('price_cents') }} as price_dollars,
        coalesce(is_active, true) as is_active,
        cast(created_at as timestamp) as created_at

    from source
    where product_id is not null
)

select * from cleaned
