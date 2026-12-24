{# 値の CSV の指標コードには、一覧の id の末尾にある周期（_A は年）が付かない #}

select
    indicator as indicator_id,
    "indicator.label" as name,
    trim(regexp_replace("description.label", '<[^>]*>', '', 'g')) as description,
    "subject.label" as subject,
    "database.label" as database_name,
    database = 'ILOEST' as is_modelled,
    "unit_measure.label" as unit,
    cast(pow(10, cast(unit_mult as integer)) as bigint) as unit_multiplier,
    cast("data.start" as integer) as first_year,
    cast("data.end" as integer) as last_year,
    strptime("last.update", '%d/%m/%Y %H:%M:%S')::date as last_updated_on,
    'https://rplumber.ilo.org/data/indicator/?id=' || id || '&format=.csv' as source_url
from {{ ref('raw_indicators') }}
