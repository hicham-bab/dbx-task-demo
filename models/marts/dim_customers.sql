with customers as (
    select * from {{ ref('stg_customers') }}
),

orders as (
    select
        customer_id,
        count(*)                                        as number_of_orders,
        sum(case when has_payment then amount_paid
                 else 0 end)                            as total_lifetime_value,
        min(order_date)                                 as first_order_date,
        max(order_date)                                 as most_recent_order_date
    from {{ ref('int_orders_with_payments') }}
    group by customer_id
),

final as (
    select
        customers.customer_id,
        customers.first_name,
        customers.last_name,
        customers.email,
        customers.country,
        customers.created_date,
        coalesce(orders.number_of_orders, 0)        as number_of_orders,
        coalesce(orders.total_lifetime_value, 0)    as total_lifetime_value,
        orders.first_order_date,
        orders.most_recent_order_date,
        case
            when coalesce(orders.total_lifetime_value, 0) >= 500 then 'high_value'
            when coalesce(orders.total_lifetime_value, 0) >= 100 then 'mid_value'
            else 'low_value'
        end as customer_segment
    from customers
    left join orders
        on customers.customer_id = orders.customer_id
)

select * from final
