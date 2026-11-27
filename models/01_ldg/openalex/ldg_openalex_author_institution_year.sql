-- ¿Qué identificadores de author e institution y qué año de afiliación entrega cada fila del lote?
WITH source AS (
    SELECT
        id AS author_id,
        institution_id,
        years,
        _load_datetime
    FROM {{ source('openalex', 'map_author_institution_year') }}
),

-- ¿Cómo tipa landing los identificadores, el año de afiliación y la fecha de carga?
casted AS (
    SELECT
        author_id::text AS author_id,
        institution_id::text AS institution_id,
        years::integer AS years,
        _load_datetime::timestamp AS _load_datetime
    FROM source
),

-- ¿Cómo representa el ghost record una afiliación sin author, institution ni año conocidos?
ghost_record AS (
    SELECT
        '!UNKNOWN'::text AS author_id,
        '!UNKNOWN'::text AS institution_id,
        -1::integer AS years,
        {{ ghost_record_load_datetime() }} AS _load_datetime
),

-- ¿Qué relaciones de afiliación entre author e institution por año se cargan en el esquema ldg_openalex?
final AS (
    SELECT
        author_id,
        institution_id,
        years,
        _load_datetime
    FROM casted

    UNION ALL

    SELECT
        author_id,
        institution_id,
        years,
        _load_datetime
    FROM ghost_record
)

SELECT *
FROM final
