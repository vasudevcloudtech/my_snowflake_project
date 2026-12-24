{{ config(materialized='table') }}
select 
C_CUSTKEY
,upper(C_NAME) as c_name
,C_ADDRESS
,C_NATIONKEY
,C_PHONE
,C_ACCTBAL
,C_MKTSEGMENT
,C_COMMENT
 from {{source('source_sf10','CUSTOMER')}}