-- すべての値の出典が ILO の推計値の指標だけが、is_modelled になっている
with sources as (
    select o.indicator_id, bool_and(c.name = 'ILO - Modelled Estimates') as all_modelled
    from {{ ref('observations') }} o
    join {{ ref('codes') }} c on c.type = 'source' and c.code = o.source_code
    group by o.indicator_id
)

select i.indicator_id, i.is_modelled, s.all_modelled
from {{ ref('indicators') }} i
join sources s using (indicator_id)
where i.is_modelled is distinct from s.all_modelled
