{{
    config(
        materialized='table'
    )
}}

with 
cte as (
    select 
        id as payment_id,
        orderid as order_id,
        PAYMENTMETHOD as payment_method,
        status as payment_status,
        {{ cents2dollars('amount') }} as payment_amount,
        created as payment_date
    from {{ source('jaffle_shop', 'stripe_payments') }} as p 
)

select * from cte