{{ config(materialized = 'table') }}

-- ¿Qué relaciones entre record y valores Dublin Core format entrega el último batch OAI?
WITH source AS (
  SELECT * FROM {{ source('oai', 'map_record_format') }}
),

-- ¿Cómo tipa landing el identificador del record, el valor format y sus fechas técnicas?
casted AS (
  SELECT
    "record_id"::text,
    "formats"::text as dc_format,
    "extract_datetime"::timestamp,
    "load_datetime"::timestamp as _load_datetime
  FROM source
),

-- ¿Cómo representa el ghost record una relación desconocida entre record y format?
ghost_record AS (
  SELECT
    '!UNKNOWN'::text as record_id,
    '!UNKNOWN'::text as dc_format,
    '1900-01-01'::timestamp as extract_datetime,
    {{ ghost_record_load_datetime() }} AS _load_datetime
),

-- ¿Qué valores Dublin Core format asociados a cada record se cargan en el esquema ldg_oai?
final AS (
  SELECT
    record_id,
    dc_format,
    extract_datetime,
    _load_datetime
  FROM casted

  UNION ALL

  SELECT
    record_id,
    dc_format,
    extract_datetime,
    _load_datetime
  FROM ghost_record
)

SELECT *
FROM final
