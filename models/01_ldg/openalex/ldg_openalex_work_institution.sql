-- ¿Qué identificadores de work e institution y qué atributos de institution entrega cada ocurrencia del lote?
WITH source AS (
    SELECT
        work_id,
        id AS institution_id,
        country_code,
        display_name,
        ror,
        type,
        _load_datetime
    FROM {{ source('openalex', 'map_work_institution') }}
),

-- ¿Cómo tipa landing los identificadores, los atributos de institution y la fecha de carga?
casted AS (
    SELECT
        work_id::text AS work_id,
        institution_id::text AS institution_id,
        country_code::text AS country_code,
        display_name::text AS display_name,
        ror::text AS ror,
        type::text AS type,
        _load_datetime::timestamp AS _load_datetime
    FROM source
),

-- ¿Cómo representa el ghost record una relación desconocida entre work e institution?
ghost_record AS (
    SELECT
        '!UNKNOWN'::text AS work_id,
        '!UNKNOWN'::text AS institution_id,
        '!UNKNOWN'::text AS country_code,
        '!UNKNOWN'::text AS display_name,
        '!UNKNOWN'::text AS ror,
        '!UNKNOWN'::text AS type,
        {{ ghost_record_load_datetime() }} AS _load_datetime
),

-- ¿Qué identificadores de work e institution y qué atributos de institution expone landing?
final AS (
    SELECT
        work_id,
        institution_id,
        country_code,
        display_name,
        ror,
        type,
        _load_datetime
    FROM casted

    UNION ALL

    SELECT
        work_id,
        institution_id,
        country_code,
        display_name,
        ror,
        type,
        _load_datetime
    FROM ghost_record
)

SELECT *
FROM final
