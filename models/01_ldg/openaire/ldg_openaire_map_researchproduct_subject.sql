{% set map_researchproduct_subject_relation = source('openaire', 'map_researchproduct_subject') %}
{% if execute %}
  {% set map_researchproduct_subject_col_names = adapter.get_columns_in_relation(map_researchproduct_subject_relation) | map(attribute='name') | map('lower') | list %}
{% else %}
  {% set map_researchproduct_subject_col_names = none %}
{% endif %}

-- ¿Qué subjects asociados a researchproduct entrega cada fila del lote de OpenAIRE?
with source as (
  select * from {{ map_researchproduct_subject_relation }}
),
-- ¿Cómo renombra y tipa landing los atributos de subject de cada researchproduct?
renamed as (
  select
    id::text as researchproduct_id,
    provenance::text as provenance,
    {{ safe_cast(map_researchproduct_subject_relation, 'subject.scheme', 'text', alias='subject_scheme', col_names=map_researchproduct_subject_col_names, default_mode='ghost') }},
    {{ safe_cast(map_researchproduct_subject_relation, 'subject.value', 'text', alias='subject_value', col_names=map_researchproduct_subject_col_names, default_mode='ghost') }},
    _load_datetime::timestamp
  from source
),
-- ¿Qué subjects con vocabulario distinto de keyword conserva landing?
filtered as (
  select
    researchproduct_id,
    provenance,
    subject_scheme,
    subject_value,
    _load_datetime
  from renamed
  where subject_scheme != 'keyword'
),
-- ¿Cómo representa el ghost record un subject desconocido de researchproduct?
ghost_record as (
  select
    '!UNKNOWN'::text as researchproduct_id,
    '!UNKNOWN'::text as provenance,
    '!UNKNOWN'::text as subject_scheme,
    '!UNKNOWN'::text as subject_value,
    {{ ghost_record_load_datetime() }} as _load_datetime
),
-- ¿Qué relaciones entre researchproduct y subject se cargan en el esquema ldg_openaire?
final as (
  select
    researchproduct_id,
    provenance,
    subject_scheme,
    subject_value,
    _load_datetime
  from filtered

  union all

  select
    researchproduct_id,
    provenance,
    subject_scheme,
    subject_value,
    _load_datetime
  from ghost_record
)

SELECT *
FROM final
