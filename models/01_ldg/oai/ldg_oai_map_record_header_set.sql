{{ config(materialized = 'table') }}

-- ¿Qué relaciones entre headers de record y set entrega ListIdentifiers en el último batch OAI?
WITH source AS (
  SELECT * FROM {{ source('oai', 'map_identifier_set') }}
),

-- ¿Cómo tipa landing los identificadores, la fuente y las fechas de cada relación?
casted AS (
  SELECT
    "record_id"::text AS record_id,
    "set_id"::text AS set_id,
    "_source_key"::text AS _source_key,
    "extract_datetime"::timestamp AS extract_datetime,
    "_load_datetime"::timestamp AS _load_datetime
  FROM source
),

-- ¿Cómo representa el ghost record una relación desconocida entre un header de record y un set?
ghost_record AS (
  SELECT
    '!UNKNOWN'::text AS record_id,
    '!UNKNOWN'::text AS set_id,
    '!UNKNOWN'::text AS _source_key,
    '1900-01-01'::timestamp AS extract_datetime,
    {{ ghost_record_load_datetime() }} AS _load_datetime
),

-- ¿Qué relaciones entre headers de record y set se cargan en el esquema ldg_oai?
final AS (
  SELECT
    record_id,
    set_id,
    _source_key,
    extract_datetime,
    _load_datetime
  FROM casted

  UNION ALL

  SELECT
    record_id,
    set_id,
    _source_key,
    extract_datetime,
    _load_datetime
  FROM ghost_record
)

SELECT *
FROM final
