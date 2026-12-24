select * from {{ ref('stg_indicators') }} order by indicator_id
