{{
  config(
    materialized = 'incremental',
    incremental_strategy = 'merge',
    unique_key = 'order_id',
    full_refresh = none,
    on_schema_change = 'append_new_columns'
  )
}}

with payment_orders as (
  select
    p.order_id,
    sum( case when p.payment_status = 'success' then p.payment_amount else  0 end ) as total_payment_amount,
    min( case when p.payment_status = 'success' then p.payment_date else null end ) as first_payment_date,
    max( case when p.payment_status = 'success' then p.payment_date else null end ) as last_payment_date,
    count(*) as payment_count
  from {{ ref('stg_stripe__payments') }} as p
  group by p.order_id
),
final_cte as (
  select
    o.order_id
    ,o.customer_id
    ,o.order_date
    ,o.order_status
    ,po.total_payment_amount
    ,po.first_payment_date
    ,po.last_payment_date
    ,po.payment_count
    {{ audit_columns() }}
  from
    {{ ref('stg_orders') }} as o
    left join payment_orders as po on o.order_id = po.order_id
)
select
  *
from final_cte
{% if is_incremental() -%}
  where
  order_date >= coalesce((select max(order_date) from {{ this }}), '1900-01-01')
{% endif -%}
order by order_date
