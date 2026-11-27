-- ¿Qué identificadores alternativos asociados a researchproduct entrega cada fila del lote de OpenAIRE?
WITH source AS (
  SELECT * FROM {{ source('openaire', 'map_researchproduct_alternateidentifier') }}
),

-- ¿Cómo renombra y tipa landing los identificadores alternativos de researchproduct?
renamed AS (
  SELECT
    id::text as researchproduct_id,
    scheme::text,
    value::text,
    _load_datetime::timestamp
  FROM source
),

-- ¿Cómo representa el ghost record un identificador alternativo desconocido de researchproduct?
ghost_record AS (
  SELECT
    '!UNKNOWN'::text as researchproduct_id,
    '!UNKNOWN'::text as scheme,
    '!UNKNOWN'::text as value,
    {{ ghost_record_load_datetime() }} as _load_datetime
),

-- ¿Qué identificadores alternativos de researchproduct se cargan en el esquema ldg_openaire?
final AS (
  SELECT
    researchproduct_id,
    scheme,
    value,
    _load_datetime
  FROM renamed

  UNION ALL

  SELECT
    researchproduct_id,
    scheme,
    value,
    _load_datetime
  FROM ghost_record
)

SELECT *
FROM final
