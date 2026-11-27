-- ¿Qué PID asociados a researchproduct entrega cada fila del lote de OpenAIRE?
with source as (
  select 
    *
  from {{ source('openaire', 'map_researchproduct_pid')}}
),

-- ¿Cómo tipa landing el identificador de researchproduct y los atributos de su PID?
casted as (
  select
    id::text as researchproduct_id,
    scheme::text as scheme,
    value::text as value,
    _load_datetime::timestamp
  from source
),
-- ¿Cómo representa el ghost record un PID desconocido de researchproduct?
ghost_record as (
  select
    '!UNKNOWN'::text as researchproduct_id,
    '!UNKNOWN'::text as scheme,
    '!UNKNOWN'::text as value,
    {{ ghost_record_load_datetime() }} as _load_datetime
),
-- ¿Qué PID de researchproduct se cargan en el esquema ldg_openaire?
final as (
  select
    researchproduct_id,
    scheme,
    value,
    _load_datetime
  from casted

  union all

  select
    researchproduct_id,
    scheme,
    value,
    _load_datetime
  from ghost_record
)

SELECT *
FROM final
