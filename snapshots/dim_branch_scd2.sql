{% snapshot branch_snapshot %}

{{
    config(
        target_schema='public',
        unique_key='BRANCH_ID',
        strategy='check',
        check_cols=[
            'IFSC_CODE',
            'BRANCH_NAME',
            'CITY',
            'REGION_ZONE',
            'BRANCH_MANAGER_ID',
            'BRANCH_TIER',
            'CONTACT_PHONE'
        ],
        post_hook="{{ snap_flag(this) }}"
    )
}}

select 
    BRANCH_ID,
    IFSC_CODE,
    BRANCH_NAME,
    CITY,
    REGION_ZONE,
    BRANCH_MANAGER_ID,
    BRANCH_TIER,
    CONTACT_PHONE,
    IS_ACTIVE,
    UPDATED_AT 
from {{ ref('stg_branch') }}

{% endsnapshot %}
