{{ config(materialized = 'table') }}

-- ¿Qué relaciones entre record y valores Dublin Core date entrega el último batch OAI?
WITH source AS (
  SELECT * FROM {{ source('oai', 'map_record_date') }}
),

-- ¿Cómo tipa landing el identificador del record, el valor date y sus fechas técnicas?
casted AS (
  SELECT
    "record_id"::text AS record_id,
    "dates"::text AS dc_date,
    "extract_datetime"::timestamp AS extract_datetime,
    "load_datetime"::timestamp AS _load_datetime
  FROM source
),

-- ¿Cómo representa el ghost record una relación desconocida entre record y date?
ghost_record AS (
  SELECT
    '!UNKNOWN'::text AS record_id,
    '!UNKNOWN'::text AS dc_date,
    '1900-01-01'::timestamp AS extract_datetime,
    {{ ghost_record_load_datetime() }} AS _load_datetime
),

-- ¿Qué valores Dublin Core date asociados a cada record se cargan en el esquema ldg_oai?
final AS (
  SELECT
    record_id,
    dc_date,
    extract_datetime,
    _load_datetime
  FROM casted

  UNION ALL

  SELECT
    record_id,
    dc_date,
    extract_datetime,
    _load_datetime
  FROM ghost_record
)

SELECT *
FROM final
