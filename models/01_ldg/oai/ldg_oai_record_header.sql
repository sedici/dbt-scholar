{{ config(materialized = 'table') }}

-- ¿Qué headers de record entrega ListIdentifiers en el último batch OAI?
WITH source AS (
  SELECT * FROM {{ source('oai', 'identifiers') }}
),

-- ¿Cómo renombra y tipa landing el estado, el contexto y las fechas de cada header de record?
casted AS (
  SELECT
    "record_id"::text AS record_id,
    "datestamp"::timestamp AS datestamp,
    "is_deleted"::boolean AS is_deleted,
    "_context"::text AS _context,
    "_source_key"::text AS _source_key,
    "_repository_identifier"::text AS _repository_identifier,
    "_institution_ror"::text AS _institution_ror,
    "_base_url"::text AS _base_url,
    "_metadata_prefix"::text AS _metadata_prefix,
    "extract_datetime"::timestamp AS extract_datetime,
    "_load_datetime"::timestamp AS _load_datetime
  FROM source
),

-- ¿Cómo representa el ghost record un header de record OAI desconocido?
ghost_record AS (
  SELECT
    '!UNKNOWN'::text AS record_id,
    '1900-01-01'::timestamp AS datestamp,
    false::boolean AS is_deleted,
    '!UNKNOWN'::text AS _context,
    '!UNKNOWN'::text AS _source_key,
    '!UNKNOWN'::text AS _repository_identifier,
    '!UNKNOWN'::text AS _institution_ror,
    '!UNKNOWN'::text AS _base_url,
    '!UNKNOWN'::text AS _metadata_prefix,
    '1900-01-01'::timestamp AS extract_datetime,
    {{ ghost_record_load_datetime() }} AS _load_datetime
),

-- ¿Qué headers de record, incluidos los eliminados, se cargan en el esquema ldg_oai?
final AS (
  SELECT
    record_id,
    datestamp,
    is_deleted,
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
    datestamp,
    is_deleted,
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
