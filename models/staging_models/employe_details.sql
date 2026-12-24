{{config(materialized='table')}}

select * from {{ref('employe')}}
where salary>10000