with orders as (
    select * from {{ ref('int_orders_with_payments') }}
),

items_agg as (
    select
        order_id,
        count(*)    as number_of_items,
        sum(line_total) as items_total
    from {{ ref('stg_order_items') }}
    group by order_id
),

final as (
    select
        orders.order_id,
        orders.customer_id,
        orders.order_date,
        orders.status,
        orders.payment_method,
        orders.order_amount,
        orders.amount_paid,
        orders.has_payment,
        coalesce(items_agg.number_of_items, 0) as number_of_items,
        coalesce(items_agg.items_total, 0)      as items_total
    from orders
    left join items_agg
        on orders.order_id = items_agg.order_id
)

select * from final
