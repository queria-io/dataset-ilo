-- 値に出るコードは、名称の一覧に必ずある
with used as (
    select distinct 'sex' as type, sex_code as code from {{ ref('observations') }}
    union
    select distinct 'classification', classification1_code from {{ ref('observations') }}
    union
    select distinct 'classification', classification2_code from {{ ref('observations') }}
    union
    select distinct 'source', source_code from {{ ref('observations') }}
    union
    select distinct 'status', status_code from {{ ref('observations') }}
    union
    select distinct 'note', unnest(string_split(note_codes, '_')) from {{ ref('observations') }}
)

select type, code from used
where code is not null and (type, code) not in (select (type, code) from {{ ref('codes') }})
union all
select distinct 'area', area_code from {{ ref('observations') }}
where area_code not in (select area_code from {{ ref('areas') }})
