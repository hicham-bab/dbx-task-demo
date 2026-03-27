with source as (
    select * from {{ source('ecommerce', 'raw_order_items') }}
),

renamed as (
    select
        order_item_id,
        order_id,
        product_id,
        quantity,
        cast(unit_price as decimal(10, 2)) as unit_price,
        quantity * cast(unit_price as decimal(10, 2)) as line_total
    from source
)

select * from renamed
