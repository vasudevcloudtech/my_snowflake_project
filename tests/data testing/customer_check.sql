SELECT *
FROM {{ ref('customer_sf10') }}
WHERE C_ACCTBAL >1000