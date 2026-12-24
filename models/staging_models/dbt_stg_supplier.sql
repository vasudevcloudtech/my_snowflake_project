{{ config(materialized='table') }}

select 
S_SUPPKEY,
S_NAME,
S_ADDRESS,
S_NATIONKEY,
S_PHONE,
S_ACCTBAL,
S_COMMENT,
INSERT_DATE from demosf.public.stg_supplier
