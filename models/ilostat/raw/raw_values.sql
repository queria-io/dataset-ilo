{# 指標ごとの値。指標によって無い列（性別・分類）があるので名前でそろえる。取得したままの形 #}

select *
from read_csv('data/values/*.csv.gz', header = true, all_varchar = true, quote = '"', union_by_name = true)
