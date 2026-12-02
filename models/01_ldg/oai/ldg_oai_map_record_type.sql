{{ config(materialized = 'table') }}

-- ¿Qué relaciones entre record y valores Dublin Core type entrega el último batch OAI?
WITH source AS (
  SELECT * FROM {{ source('oai', 'map_record_type') }}
),

-- ¿Cómo tipa landing el identificador del record, el valor type y sus fechas técnicas?
casted AS (
  SELECT
    "record_id"::text,
    "types"::text as dc_type,
    "extract_datetime"::timestamp,
    "load_datetime"::timestamp as _load_datetime
  FROM source
),

-- ¿Cómo representa el ghost record una relación desconocida entre record y type?
ghost_record AS (
  SELECT
    '!UNKNOWN'::text as record_id,
    '!UNKNOWN'::text as dc_type,
    '1900-01-01'::timestamp as extract_datetime,
    {{ ghost_record_load_datetime() }} AS _load_datetime
),

-- ¿Qué valores Dublin Core type asociados a cada record se cargan en el esquema ldg_oai?
final AS (
  SELECT
    record_id,
    dc_type,
    extract_datetime,
    _load_datetime
  FROM casted

  UNION ALL

  SELECT
    record_id,
    dc_type,
    extract_datetime,
    _load_datetime
  FROM ghost_record
)

SELECT *
FROM final
