{# 値。指標と国・地域に絞り込んで読むことが多いので、その順に並べる #}

select o.*, i.source_url
from {{ ref('stg_observations') }} o
join {{ ref('stg_indicators') }} i using (indicator_id)
order by o.indicator_id, o.area_code, o.sex_code, o.classification1_code, o.classification2_code, o.source_code, o.year
