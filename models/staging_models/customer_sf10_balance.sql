{{config(materialized='table')}}

select * ,
case when C_ACCTBAL<2000
then 'Low'
else 'max'
end as balance_status 
from {{ref('customer_sf10')}}