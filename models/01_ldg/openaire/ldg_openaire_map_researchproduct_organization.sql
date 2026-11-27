-- ¿Qué relaciones entre researchproduct y organization entrega cada fila del lote de OpenAIRE?
with source as (
  select * from {{ source('openaire', 'map_researchproduct_organization') }}
),
-- ¿Cómo tipa landing los identificadores de researchproduct y organization?
renamed as (
  select
    researchproduct_id::text,
    organization_id::text,
    _load_datetime::timestamp
  from source
),
-- ¿Cómo representa el ghost record una relación desconocida entre researchproduct y organization?
ghost_record as (
  select
    '!UNKNOWN'::text as researchproduct_id,
    '!UNKNOWN'::text as organization_id,
    {{ ghost_record_load_datetime() }} as _load_datetime
),
-- ¿Qué relaciones entre researchproduct y organization se cargan en el esquema ldg_openaire?
final as (
  select
    researchproduct_id,
    organization_id,
    _load_datetime
  from renamed

  union all

  select
    researchproduct_id,
    organization_id,
    _load_datetime
  from ghost_record
)

SELECT *
FROM final
