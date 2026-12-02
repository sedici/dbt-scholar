{{ config(materialized = 'table') }}

-- ¿Qué relaciones entre record y set entrega el último batch OAI?
WITH source AS (
  SELECT * FROM {{ source('oai', 'map_record_set') }}
),

-- ¿Qué contexto único del record corresponde a cada extracción de la relación?
record_context AS (
  SELECT
    "record_id"::text AS record_id,
    "extract_datetime"::timestamp AS extract_datetime,
    MIN("_context"::text) AS _context,
    MIN("_source_key"::text) AS _source_key,
    MIN("_repository_identifier"::text) AS _repository_identifier,
    MIN("_institution_ror"::text) AS _institution_ror,
    MIN("_base_url"::text) AS _base_url,
    MIN("_metadata_prefix"::text) AS _metadata_prefix
  FROM {{ source('oai', 'records') }}
  WHERE "record_id" IS NOT NULL
  GROUP BY "record_id"::text, "extract_datetime"::timestamp
  HAVING COUNT(DISTINCT "_repository_identifier"::text) = 1
),

-- ¿Cómo tipa landing la relación y le incorpora el contexto de su record?
casted AS (
  SELECT
    source."record_id"::text,
    source."set_id"::text,
    context._context,
    context._source_key,
    context._repository_identifier,
    context._institution_ror,
    context._base_url,
    context._metadata_prefix,
    source."extract_datetime"::timestamp,
    source."load_datetime"::timestamp AS _load_datetime
  FROM source
  LEFT JOIN record_context AS context
    ON source."record_id" = context.record_id
   AND source."extract_datetime"::timestamp = context.extract_datetime
),

-- ¿Cómo representa el ghost record una relación desconocida entre record y set?
ghost_record AS (
  SELECT
    '!UNKNOWN'::text AS record_id,
    '!UNKNOWN'::text AS set_id,
    '!UNKNOWN'::text AS _context,
    '!UNKNOWN'::text AS _source_key,
    '!UNKNOWN'::text AS _repository_identifier,
    '!UNKNOWN'::text AS _institution_ror,
    '!UNKNOWN'::text AS _base_url,
    '!UNKNOWN'::text AS _metadata_prefix,
    '1900-01-01'::timestamp AS extract_datetime,
    {{ ghost_record_load_datetime() }} AS _load_datetime
),

-- ¿Qué relaciones entre record y set por repositorio y extracción se cargan en el esquema ldg_oai?
final AS (
  SELECT
    record_id,
    set_id,
    _context,
    _source_key,
    _repository_identifier,
    _institution_ror,
    _base_url,
    _metadata_prefix,
    extract_datetime,
    _load_datetime
  FROM casted

  UNION ALL

  SELECT
    record_id,
    set_id,
    _context,
    _source_key,
    _repository_identifier,
    _institution_ror,
    _base_url,
    _metadata_prefix,
    extract_datetime,
    _load_datetime
  FROM ghost_record
)

SELECT *
FROM final
