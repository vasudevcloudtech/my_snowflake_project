with base_orders as(
    select O_CUSTKEY,
    O_TOTALPRICE,
    O_ORDERSTATUS,
    O_ORDERDATE,
    O_ORDERKEY from {{ ref('stg_orders')}}
),
base2_orders as(
    select O_ORDERKEY,sum(O_TOTALPRICE) as total_price from base_orders
    group by O_ORDERKEY
)
select O_ORDERKEY,total_price from base2_orders 

