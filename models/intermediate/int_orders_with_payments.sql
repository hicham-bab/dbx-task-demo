-- Joins orders to their successful payment record.
-- An order is "completed" when a successful payment exists.
-- This model is ephemeral — it materialises inline into downstream marts.

with orders as (
    select * from {{ ref('stg_orders') }}
),

payments as (
    select
        order_id,
        amount      as amount_paid,
        payment_date,
        status      as payment_status
    from {{ ref('stg_payments') }}
    where status = 'success'
),

joined as (
    select
        orders.order_id,
        orders.customer_id,
        orders.order_date,
        orders.status,
        orders.order_amount,
        orders.payment_method,
        payments.amount_paid,
        payments.payment_date,
        case
            when payments.order_id is not null then true
            else false
        end as has_payment
    from orders
    left join payments
        on orders.order_id = payments.order_id
)

select * from joined
