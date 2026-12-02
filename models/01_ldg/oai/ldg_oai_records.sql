{{ config(materialized = 'table') }}

-- ¿Qué atributos de cada record entrega el último batch OAI?
WITH source AS (
  SELECT * FROM {{ source('oai', 'records') }}
),

-- ¿Cómo renombra y tipa landing los atributos y el contexto de cada record?
casted AS (
  SELECT
    "record_id"::text,
    "col_id"::text,
    "title"::text,
    {{ str_to_date("date_issued") }}::timestamp AS date_issued,
    "_context"::text,
    "_source_key"::text,
    "_repository_identifier"::text,
    "_institution_ror"::text,
    "_base_url"::text,
    "_metadata_prefix"::text,
    "extract_datetime"::timestamp,
    "load_datetime"::timestamp AS _load_datetime
  FROM source
),

-- ¿Cómo representa el ghost record un record OAI desconocido?
ghost_record AS (
  SELECT
    '!UNKNOWN'::text as record_id,
    '!UNKNOWN'::text as col_id,
    '!UNKNOWN'::text as title,
    '1900-01-01'::timestamp as date_issued,
    '!UNKNOWN'::text as "_context",
    '!UNKNOWN'::text as _source_key,
    '!UNKNOWN'::text as _repository_identifier,
    '!UNKNOWN'::text as _institution_ror,
    '!UNKNOWN'::text as _base_url,
    '!UNKNOWN'::text as _metadata_prefix,
    '1900-01-01'::timestamp as extract_datetime,
    {{ ghost_record_load_datetime() }} AS _load_datetime
),

-- ¿Qué records OAI se cargan en el esquema ldg_oai?
final AS (
  SELECT
    record_id,
    col_id,
    title,
    date_issued,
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
    col_id,
    title,
    date_issued,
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
