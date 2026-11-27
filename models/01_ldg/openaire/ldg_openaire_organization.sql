{% set organization_relation = source('openaire', 'organization') %}
{% if execute %}
  {% set organization_col_names = adapter.get_columns_in_relation(organization_relation) | map(attribute='name') | map('lower') | list %}
{% else %}
  {% set organization_col_names = none %}
{% endif %}

-- ¿Qué registros de organization entrega el lote de OpenAIRE?
with source as (
  select * from {{ organization_relation }}
),
-- ¿Cómo renombra y tipa landing los atributos de organization?
base as (
  select 
    organization_id::text,
    acronym::text,
    {{ safe_cast(organization_relation, 'legalName', 'text', alias='legalname', col_names=organization_col_names, default_mode='ghost') }},
    _load_datetime::timestamp
  from source
),
-- ¿Cómo representa el ghost record una organization desconocida?
ghost_record as (
  select
    '!UNKNOWN'::text as organization_id,
    '!UNKNOWN'::text as acronym,
    '!UNKNOWN'::text as legalname,
    {{ ghost_record_load_datetime() }} as _load_datetime
),
-- ¿Qué registros de organization se cargan en el esquema ldg_openaire?
final as (
  select
    organization_id,
    acronym,
    legalname,
    _load_datetime
  from base

  union all

  select
    organization_id,
    acronym,
    legalname,
    _load_datetime
  from ghost_record
)

SELECT *
FROM final
