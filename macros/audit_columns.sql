{% macro audit_columns() %}
    ,{{ dbt.current_timestamp() }} _dbt_created_at
    ,'{{ invocation_id }}' _dbt_invocation_id
{% endmacro %}