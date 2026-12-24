{{config(materialized='incremental',unique_key='E_ID',incremental_strategy='merge')}}

select * from DEMOSF.PUBLIC.EMPLOYE11

{% if is_incremental() %}

where updated_at>(select max(updated_at) from {{this}})

{% endif %}
