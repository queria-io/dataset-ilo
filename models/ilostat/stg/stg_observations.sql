{# 注記のコードは「種類:番号」で、1 つの列に _ でつないで複数入る #}

select
    indicator as indicator_id,
    ref_area as area_code,
    source as source_code,
    sex as sex_code,
    classif1 as classification1_code,
    classif2 as classification2_code,
    cast(time as integer) as year,
    cast(obs_value as double) as value,
    obs_status as status_code,
    nullif(concat_ws('_', note_classif, note_indicator, note_source), '') as note_codes
from {{ ref('raw_values') }}
where obs_value is not null
