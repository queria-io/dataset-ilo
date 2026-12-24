-- 失業率が、失業者数 ÷ 労働力人口と合う（どちらも ILO の推計値。丸めの差があるので労働力 100 万人以上で比べる）
with v as (
    select * from {{ ref('observations') }}
    where sex_code = 'SEX_T' and classification1_code = 'AGE_YTHADULT_YGE15'
)

select r.area_code, r.year, r.value, 100 * u.value / l.value as expected
from v r
join v u on u.indicator_id = 'UNE_2UNE_SEX_AGE_NB' and u.area_code = r.area_code and u.year = r.year
join v l on l.indicator_id = 'EAP_2EAP_SEX_AGE_NB' and l.area_code = r.area_code and l.year = r.year
where r.indicator_id = 'UNE_2EAP_SEX_AGE_RT' and l.value >= 1000 and abs(r.value - 100 * u.value / l.value) > 0.02
