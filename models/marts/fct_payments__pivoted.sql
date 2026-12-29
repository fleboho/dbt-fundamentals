{{
  config(
    materialized = 'incremental',
    incremental_strategy = 'merge',
    unique_key = 'order_id',
    full_refresh = none,
    on_schema_change = 'append_new_columns'
  )
}}

{% set payment_methods = ['bank_transfer', 'coupon', 'credit_card', 'gift_card'] %}

with 
payments as (
  select * 
  from {{ ref('stg_stripe__payments') }} as p
  where payment_status = 'success'
),
final_cte as (
  select
    p.order_id

    ,sum(payment_amount) as total_payment_amount
    {% for method in payment_methods %}
        ,sum(case when p.payment_method == '{{ method }}') then payment_amount else  end) {{method}}_amount
    {% endfor %}
  from payment as o
  group by p.order_id
)
select
  *
from final_cte