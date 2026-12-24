{{ config(materialized='table')}}

select 
c.C_CUSTKEY
,c.c_name
,c.C_ADDRESS
,c.C_NATIONKEY
,o.O_ORDERKEY
,o.O_CUSTKEY
,o.O_ORDERSTATUS
,o.O_TOTALPRICE
from {{ref('int_customer')}} c
join {{ ref('stg_orders')}} o
on C_CUSTKEY=O_CUSTKEY 