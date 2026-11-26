-- ¿Qué relaciones entre autores y topics fueron cargadas desde OpenAlex?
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

-- ¿Qué tipos conforman el contrato landing de la relación autor-topic?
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

-- ¿Qué registro técnico representa una relación autor-topic desconocida?
ghost_record AS (
    SELECT
        '!UNKNOWN'::text AS author_id,
        -1::integer AS work_count,
        '!UNKNOWN'::text AS topic_id,
        '!UNKNOWN'::text AS domain_id,
        '!UNKNOWN'::text AS field_id,
        '!UNKNOWN'::text AS subfield_id,
        {{ dbt_date.today() }} AS _load_datetime
),

-- ¿Qué relaciones autor-topic expone landing para su modelado posterior?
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
