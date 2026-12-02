{{ config(materialized = 'table') }}

-- ¿Qué relaciones entre record y valores Dublin Core identifier entrega el último batch OAI?
WITH source AS (
  SELECT * FROM {{ source('oai', 'map_record_identifier') }}
),

-- ¿Cómo tipa landing el identificador del record, el valor identifier y sus fechas técnicas?
casted AS (
  SELECT
    "record_id"::text,
    "identifiers"::text as dc_identifier,
    "extract_datetime"::timestamp,
    "load_datetime"::timestamp as _load_datetime
  FROM source
),

-- ¿Cómo representa el ghost record una relación desconocida entre record e identifier?
ghost_record AS (
  SELECT
    '!UNKNOWN'::text as record_id,
    '!UNKNOWN'::text as dc_identifier,
    '1900-01-01'::timestamp as extract_datetime,
    {{ ghost_record_load_datetime() }} AS _load_datetime
),

-- ¿Qué valores Dublin Core identifier asociados a cada record se cargan en el esquema ldg_oai?
final AS (
  SELECT
    record_id,
    dc_identifier,
    extract_datetime,
    _load_datetime
  FROM casted

  UNION ALL

  SELECT
    record_id,
    dc_identifier,
    extract_datetime,
    _load_datetime
  FROM ghost_record
)

SELECT *
FROM final
