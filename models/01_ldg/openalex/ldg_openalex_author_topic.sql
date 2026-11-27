-- ¿Qué identificadores de author y topic y qué atributos asociados entrega cada fila del lote?
WITH source AS (
    SELECT
        id AS author_id,
        count AS work_count,
        id_topic AS topic_id,
        domain_id,
        field_id,
        subfield_id,
        _load_datetime
    FROM {{ source('openalex', 'map_author_topic') }}
),

-- ¿Cómo tipa landing los identificadores, el conteo de works y la jerarquía del topic?
casted AS (
    SELECT
        author_id::text AS author_id,
        work_count::integer AS work_count,
        topic_id::text AS topic_id,
        domain_id::text AS domain_id,
        field_id::text AS field_id,
        subfield_id::text AS subfield_id,
        _load_datetime::timestamp AS _load_datetime
    FROM source
),

-- ¿Cómo representa el ghost record una relación desconocida entre author y topic?
ghost_record AS (
    SELECT
        '!UNKNOWN'::text AS author_id,
        -1::integer AS work_count,
        '!UNKNOWN'::text AS topic_id,
        '!UNKNOWN'::text AS domain_id,
        '!UNKNOWN'::text AS field_id,
        '!UNKNOWN'::text AS subfield_id,
        {{ ghost_record_load_datetime() }} AS _load_datetime
),

-- ¿Qué identificadores de author y topic, atributos del topic y atributos de su relación expone landing?
final AS (
    SELECT
        author_id,
        work_count,
        topic_id,
        domain_id,
        field_id,
        subfield_id,
        _load_datetime
    FROM casted

    UNION ALL

    SELECT
        author_id,
        work_count,
        topic_id,
        domain_id,
        field_id,
        subfield_id,
        _load_datetime
    FROM ghost_record
)

SELECT *
FROM final
