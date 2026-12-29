{{
  config(
    materialized = 'table'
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
    ,count(*) payment_count
    ,sum(p.payment_amount) as total_payment_amount

    {% for method in payment_methods %}
      ,sum(case when p.payment_method == '{{ method }}' then p.payment_amount else 0 end) {{method}}_amount
    {% endfor %}
  from payments as p
  group by p.order_id
)
select
  *
from final_cte