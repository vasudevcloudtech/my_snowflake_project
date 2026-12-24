{% macro snap_flag(table_name) %}
    update {{ table_name }}
    set is_active = 
        case 
        when dbt_valid_to is null then true
        else false
    end;
{% endmacro %}