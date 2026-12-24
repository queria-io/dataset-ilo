{# 分類 1 と分類 2 は同じコードが両方に出るので、union で 1 つにする #}

select 'sex' as type, sex as code, "sex.label" as name from {{ ref('raw_sex') }}
union
select 'classification', classif1, "classif1.label" from {{ ref('raw_classif1') }}
union
select 'classification', classif2, "classif2.label" from {{ ref('raw_classif2') }}
union
select 'source', source, "source.label" from {{ ref('raw_source') }}
union
select 'status', obs_status, "obs_status.label" from {{ ref('raw_obs_status') }} where obs_status is not null
union
select 'note', note_classif, "note_classif.label" from {{ ref('raw_note_classif') }} where note_classif is not null
union
select 'note', note_indicator, "note_indicator.label" from {{ ref('raw_note_indicator') }} where note_indicator is not null
union
select 'note', note_source, "note_source.label" from {{ ref('raw_note_source') }} where note_source is not null
