with source as (
    select * from {{ source('ecommerce', 'raw_customers') }}
),

renamed as (
    select
        customer_id,
        first_name,
        last_name,
        email,
        country,
        cast(created_at as date) as created_date
    from source
)

select * from renamed
