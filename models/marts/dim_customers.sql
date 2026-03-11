-- dim_customers.sql
-- Customer dimension with lifetime metrics

select
    c.customer_id,
    c.email,
    c.full_name,
    c.country,
    c.city,
    c.signed_up_at,
    c.signup_date,
    coalesce(lt.total_orders, 0) as total_orders,
    coalesce(lt.lifetime_revenue, 0) as lifetime_revenue,
    coalesce(lt.avg_order_value, 0) as avg_order_value,
    lt.first_order_date,
    lt.last_order_date,
    coalesce(lt.days_since_last_order, 9999) as days_since_last_order,
    coalesce(lt.frequency_segment, 'never_ordered') as frequency_segment,

    -- Is the customer active? (ordered in the last 90 days)
    case
        when lt.days_since_last_order <= 90 then true
        else false
    end as is_active

from {{ ref('stg_customers') }} c
left join {{ ref('int_customer_lifetime') }} lt
    on c.customer_id = lt.customer_id
