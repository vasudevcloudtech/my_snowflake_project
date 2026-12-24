select 
C_CUSTKEY
,C_ADDRESS
,C_NATIONKEY
,{{check_balance('C_ACCTBAL')}} as balance_category
from {{ ref('customer_sf10')}}