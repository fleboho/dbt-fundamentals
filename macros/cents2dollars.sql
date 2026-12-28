{% macro cents2dollars(column_name, decimals = 2) %}
    round({{column_name}}, {{decimals}})
{% endmacro %}