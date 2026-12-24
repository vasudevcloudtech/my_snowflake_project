{{ config(
    materialized = 'incremental',
    unique_key = 'order_id'
) }}

SELECT
    ORDER_ID,
    CUSTOMER_ID,
    ORDER_STATUS,
    AMOUNT,
    UPDATED_AT
FROM DEMOSF.PUBLIC.ORDERS

{% if is_incremental() %}
WHERE UPDATED_AT >= DATEADD(day, -1, CURRENT_TIMESTAMP())
{% endif %}

QUALIFY ROW_NUMBER() OVER (
    PARTITION BY order_id
    ORDER BY UPDATED_AT DESC
) = 1