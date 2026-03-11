-- stg_customers.sql

with source as (
    select * from {{ source('raw', 'customers') }}
),

cleaned as (
    select
        customer_id,
        lower(trim(email)) as email,
        trim(first_name) as first_name,
        trim(last_name) as last_name,
        concat(trim(first_name), ' ', trim(last_name)) as full_name,
        cast(created_at as timestamp) as signed_up_at,
        date(created_at) as signup_date,
        coalesce(country, 'unknown') as country,
        coalesce(city, 'unknown') as city

    from source
    where customer_id is not null
)

select * from cleaned
