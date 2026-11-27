{% set map_work_topic_relation = source('openalex', 'map_work_topic') %}
{% if execute %}
  {% set map_work_topic_col_names = adapter.get_columns_in_relation(map_work_topic_relation) | map(attribute='name') | map('lower') | list %}
{% else %}
  {% set map_work_topic_col_names = none %}
{% endif %}

-- ¿Qué asignaciones entre work y topic entrega el lote de OpenAlex?
WITH source AS (
    SELECT *
    FROM {{ map_work_topic_relation }}
),

-- ¿Qué asignaciones poseen un topic identificable y cómo tipa landing sus identificadores y atributos?
casted AS (
    SELECT
        id::text AS work_id,
        display_name::text AS display_name,
        topic_id::text AS topic_id,
        score::double precision AS score,
        {{ safe_cast(map_work_topic_relation, 'domain.display_name', 'text', alias='domain_display_name', col_names=map_work_topic_col_names, default_mode='ghost') }},
        {{ safe_cast(map_work_topic_relation, 'domain.id', 'text', alias='domain_id', col_names=map_work_topic_col_names, default_mode='ghost') }},
        {{ safe_cast(map_work_topic_relation, 'field.display_name', 'text', alias='field_display_name', col_names=map_work_topic_col_names, default_mode='ghost') }},
        {{ safe_cast(map_work_topic_relation, 'field.id', 'text', alias='field_id', col_names=map_work_topic_col_names, default_mode='ghost') }},
        {{ safe_cast(map_work_topic_relation, 'subfield.display_name', 'text', alias='subfield_display_name', col_names=map_work_topic_col_names, default_mode='ghost') }},
        {{ safe_cast(map_work_topic_relation, 'subfield.id', 'text', alias='subfield_id', col_names=map_work_topic_col_names, default_mode='ghost') }},
        _load_datetime::timestamp AS _load_datetime
    FROM source
    WHERE NULLIF(BTRIM(topic_id::text), '') IS NOT NULL
),

-- ¿Cómo representa el ghost record una asignación desconocida entre work y topic?
ghost_record AS (
    SELECT
        '!UNKNOWN'::text AS work_id,
        '!UNKNOWN'::text AS display_name,
        '!UNKNOWN'::text AS topic_id,
        -1.0::double precision AS score,
        '!UNKNOWN'::text AS domain_display_name,
        '!UNKNOWN'::text AS domain_id,
        '!UNKNOWN'::text AS field_display_name,
        '!UNKNOWN'::text AS field_id,
        '!UNKNOWN'::text AS subfield_display_name,
        '!UNKNOWN'::text AS subfield_id,
        {{ ghost_record_load_datetime() }} AS _load_datetime
),

-- ¿Qué identificadores de work y topic, atributos del topic y atributos de su asignación expone landing?
final AS (
    SELECT
        work_id,
        display_name,
        topic_id,
        score,
        domain_display_name,
        domain_id,
        field_display_name,
        field_id,
        subfield_display_name,
        subfield_id,
        _load_datetime
    FROM casted

    UNION ALL

    SELECT
        work_id,
        display_name,
        topic_id,
        score,
        domain_display_name,
        domain_id,
        field_display_name,
        field_id,
        subfield_display_name,
        subfield_id,
        _load_datetime
    FROM ghost_record
)

SELECT *
FROM final
