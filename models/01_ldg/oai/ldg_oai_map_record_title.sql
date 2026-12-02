{{ config(materialized = 'table') }}

-- ¿Qué relaciones entre record y valores Dublin Core title entrega el último batch OAI?
WITH source AS (
  SELECT * FROM {{ source('oai', 'map_record_title') }}
),

-- ¿Cómo tipa landing el identificador del record, el valor title y sus fechas técnicas?
casted AS (
  SELECT
    "record_id"::text AS record_id,
    "titles"::text AS dc_title,
    "extract_datetime"::timestamp AS extract_datetime,
    "load_datetime"::timestamp AS _load_datetime
  FROM source
),

-- ¿Cómo representa el ghost record una relación desconocida entre record y title?
ghost_record AS (
  SELECT
    '!UNKNOWN'::text AS record_id,
    '!UNKNOWN'::text AS dc_title,
    '1900-01-01'::timestamp AS extract_datetime,
    {{ ghost_record_load_datetime() }} AS _load_datetime
),

-- ¿Qué valores Dublin Core title asociados a cada record se cargan en el esquema ldg_oai?
final AS (
  SELECT
    record_id,
    dc_title,
    extract_datetime,
    _load_datetime
  FROM casted

  UNION ALL

  SELECT
    record_id,
    dc_title,
    extract_datetime,
    _load_datetime
  FROM ghost_record
)

SELECT *
FROM final
