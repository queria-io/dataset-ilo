select * from {{ ref('stg_codes') }} order by type, code
