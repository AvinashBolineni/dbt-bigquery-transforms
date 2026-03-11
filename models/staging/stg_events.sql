-- stg_events.sql
-- Light cleaning on raw events: rename columns, cast types, drop test data

with source as (
    select * from {{ source('raw', 'events') }}
),

cleaned as (
    select
        event_id,
        event_type,
        user_id,
        cast(event_timestamp as timestamp) as event_at,
        date(event_timestamp) as event_date,
        extract(hour from event_timestamp) as event_hour,
        session_id,
        page_url,
        coalesce(device_type, 'unknown') as device_type,
        coalesce(country, 'unknown') as country,
        properties,
        _loaded_at

    from source
    where event_id is not null
      and event_type is not null
      -- filter out internal test events
      {% if var('filter_test_orders', true) %}
      and user_id not like 'test_%'
      {% endif %}
)

select * from cleaned
