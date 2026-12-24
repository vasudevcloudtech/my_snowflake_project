{% snapshot cust_snapshot %}

{{
    config(
        target_schema='PUBLIC',
        unique_key='C_ID',
        strategy='timestamp',
        updated_at='UPDATED_AT'
    )
}}

SELECT * 
FROM  DEMOSF.PUBLIC.CUSTOMER_DATA
{% endsnapshot %}