{{ config(materialized = 'table') }}

-- ¿Qué atributos de cada set entrega el directorio del último batch OAI?
WITH source AS (
    SELECT *
    FROM {{ source('oai', 'sets') }}
),

-- ¿Cómo renombra y tipa landing los atributos, el contexto y la partición de cada set?
casted AS (
    SELECT
        "setSpec"::text AS set_id,
        "setName"::text AS set_name,
        "_source_key"::text,
        "_repository_identifier"::text,
        "_institution_ror"::text,
        "_base_url"::text,
        "_context"::text,
        "_partition_id"::text,
        "extract_datetime"::timestamp AS extract_datetime,
        "load_datetime"::timestamp AS _load_datetime
    FROM source
    WHERE "setSpec" IS NOT NULL
),

-- ¿Cómo representa el ghost record un set OAI desconocido?
ghost_record AS (
    SELECT
        '!UNKNOWN'::text AS set_id,
        '!UNKNOWN'::text AS set_name,
        '!UNKNOWN'::text AS _source_key,
        '!UNKNOWN'::text AS _repository_identifier,
        '!UNKNOWN'::text AS _institution_ror,
        '!UNKNOWN'::text AS _base_url,
        '!UNKNOWN'::text AS _context,
        '!UNKNOWN'::text AS _partition_id,
        '1900-01-01'::timestamp AS extract_datetime,
        {{ ghost_record_load_datetime() }} AS _load_datetime
),

-- ¿Qué observaciones de set por repositorio y extracción se cargan en el esquema ldg_oai?
final AS (
    SELECT
        set_id,
        set_name,
        _source_key,
        _repository_identifier,
        _institution_ror,
        _base_url,
        _context,
        _partition_id,
        extract_datetime,
        _load_datetime
    FROM casted

    UNION ALL

    SELECT
        set_id,
        set_name,
        _source_key,
        _repository_identifier,
        _institution_ror,
        _base_url,
        _context,
        _partition_id,
        extract_datetime,
        _load_datetime
    FROM ghost_record
)

SELECT *
FROM final
