{% macro check_balance(column_name) %}
    case when {{column_name}}<1000 then 'low'
    else 'high'
    end 
{% endmacro %}