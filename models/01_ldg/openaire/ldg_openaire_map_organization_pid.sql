-- ¿Qué relaciones entre organization y PID entrega cada fila del lote de OpenAIRE?
with source as (
  select * from {{ source('openaire', 'map_organization_pid') }}
),
-- ¿Cómo tipa landing los identificadores de organization y PID?
base as (
  select 
    organization_id::text,
    pid_scheme::text,
    pid_value::text,
    _load_datetime::timestamp
  from source
),
-- ¿Cómo representa el ghost record una relación desconocida entre organization y PID?
ghost_record as (
  select
    '!UNKNOWN'::text as organization_id,
    '!UNKNOWN'::text as pid_scheme,
    '!UNKNOWN'::text as pid_value,
    {{ ghost_record_load_datetime() }} as _load_datetime
),
-- ¿Qué relaciones entre organization y PID se cargan en el esquema ldg_openaire?
final as (
  select
    organization_id,
    pid_scheme,
    pid_value,
    _load_datetime
  from base

  union all

  select
    organization_id,
    pid_scheme,
    pid_value,
    _load_datetime
  from ghost_record
)

SELECT *
FROM final
