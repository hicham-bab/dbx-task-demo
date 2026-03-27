with source as (
    select * from {{ source('ecommerce', 'raw_payments') }}
),

renamed as (
    select
        payment_id,
        order_id,
        cast(payment_date as date) as payment_date,
        cast(amount as decimal(10, 2)) as amount,
        payment_method,
        status
    from source
)

select * from renamed
