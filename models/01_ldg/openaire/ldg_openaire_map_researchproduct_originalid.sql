{% set map_researchproduct_originalid_relation = source('openaire', 'map_researchproduct_originalid') %}
{% if execute %}
  {% set map_researchproduct_originalid_col_names = adapter.get_columns_in_relation(map_researchproduct_originalid_relation) | map(attribute='name') | map('lower') | list %}
{% else %}
  {% set map_researchproduct_originalid_col_names = none %}
{% endif %}

-- ¿Qué identificadores originales asociados a researchproduct entrega cada fila del lote de OpenAIRE?
with source as (
  select * from {{ map_researchproduct_originalid_relation }}
),
-- ¿Cómo renombra y tipa landing los identificadores originales de researchproduct?
base as (
  select 
    id::text as researchproduct_id,
    {{ safe_cast(map_researchproduct_originalid_relation, 'originalIds', 'text', alias='original_id', col_names=map_researchproduct_originalid_col_names, default_mode='ghost') }},
    _load_datetime::timestamp
 from source
),
-- ¿Cómo representa el ghost record un identificador original desconocido de researchproduct?
ghost_record as (
  select
    '!UNKNOWN'::text as researchproduct_id,
    '!UNKNOWN'::text as original_id,
    {{ ghost_record_load_datetime() }} as _load_datetime
),
-- ¿Qué identificadores originales de researchproduct se cargan en el esquema ldg_openaire?
final as (
  select
    researchproduct_id,
    original_id,
    _load_datetime
  from base

  union all

  select
    researchproduct_id,
    original_id,
    _load_datetime
  from ghost_record
)

SELECT *
FROM final
