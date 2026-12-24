-- 1 行が 1 指標の 1 国・地域・1 調査・1 性別・1 分類の 1 年
select
    indicator_id, area_code, source_code, sex_code, classification1_code, classification2_code, year, count(*) as n
from {{ ref('observations') }}
group by all
having count(*) > 1
