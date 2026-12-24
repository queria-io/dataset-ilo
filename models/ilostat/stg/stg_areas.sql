{# X で始まるコードは、世界・地域・所得区分などの集計 #}

select
    ref_area as area_code,
    "ref_area.label" as name,
    ref_area like 'X%' as is_aggregate
from {{ ref('raw_ref_area') }}
