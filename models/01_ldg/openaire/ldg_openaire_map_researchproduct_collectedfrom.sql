-- ¿Qué relaciones entre researchproduct y datasource entrega cada fila del lote de OpenAIRE?
with source as (
  select * from {{ source('openaire', 'map_researchproduct_collectedfrom') }}
),
-- ¿Cómo renombra y tipa landing la procedencia de cada researchproduct?
renamed as (
  select
    researchproduct_id::text,
    datasource_id::text,
    value::text,
    _load_datetime::timestamp
  from source
),
-- ¿Cómo representa el ghost record una procedencia desconocida de researchproduct?
ghost_record as (
  select
    '!UNKNOWN'::text as researchproduct_id,
    '!UNKNOWN'::text as datasource_id,
    '!UNKNOWN'::text as value,
    {{ ghost_record_load_datetime() }} as _load_datetime
),
-- ¿Qué relaciones de procedencia entre researchproduct y datasource se cargan en el esquema ldg_openaire?
final as (
  select
    researchproduct_id,
    datasource_id,
    value,
    _load_datetime
  from renamed

  union all

  select
    researchproduct_id,
    datasource_id,
    value,
    _load_datetime
  from ghost_record
)

SELECT *
FROM final
