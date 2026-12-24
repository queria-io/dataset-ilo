-- 種類とコードごとに 1 行
select type, code, count(*) as n
from {{ ref('codes') }}
group by all
having count(*) > 1
