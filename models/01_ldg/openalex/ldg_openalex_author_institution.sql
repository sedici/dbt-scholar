-- ¿Qué identificadores de author e institution y qué fecha de carga entrega cada ocurrencia del lote?
WITH source AS (
    SELECT
        author_id,
        id AS institution_id,
        _load_datetime
    FROM {{ source('openalex', 'map_author_institution') }}
),

-- ¿Cómo tipa landing los identificadores y la fecha de carga de la relación entre author e institution?
casted AS (
    SELECT
        author_id::text AS author_id,
        institution_id::text AS institution_id,
        _load_datetime::timestamp AS _load_datetime
    FROM source
),

-- ¿Cómo representa el ghost record una relación desconocida entre author e institution?
ghost_record AS (
    SELECT
        '!UNKNOWN'::text AS author_id,
        '!UNKNOWN'::text AS institution_id,
        {{ ghost_record_load_datetime() }} AS _load_datetime
),

-- ¿Qué identificadores de author e institution expone landing para representar su relación?
final AS (
    SELECT
        author_id,
        institution_id,
        _load_datetime
    FROM casted

    UNION ALL

    SELECT
        author_id,
        institution_id,
        _load_datetime
    FROM ghost_record
)

SELECT *
FROM final
