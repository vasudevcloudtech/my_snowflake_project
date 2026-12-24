{{ config(materialized='table')}}

select
S_SUPPKEY,
upper(S_NAME) as s_name,
S_ADDRESS,
S_NATIONKEY,
S_PHONE,
cast(S_ACCTBAL as number(12,2)) as s_acctbal,
S_COMMENT,
INSERT_DATE from {{ref('dbt_stg_supplier')}}
qualify row_number() over(partition by S_SUPPKEY order by INSERT_DATE)=1