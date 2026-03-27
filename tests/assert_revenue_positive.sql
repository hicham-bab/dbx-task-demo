-- Assert: every completed order must have a positive payment amount.
-- Fails if amount_paid is null or <= 0 for any order that has a payment.
-- This is the canary test: if the payment feed goes stale, orders will
-- accumulate with has_payment = false and amount_paid = null, but completed
-- orders with bad amounts will surface here.

select
    order_id,
    amount_paid,
    has_payment
from {{ ref('fct_orders') }}
where
    has_payment = true
    and (amount_paid is null or amount_paid <= 0)
