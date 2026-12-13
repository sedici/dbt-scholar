{% set researchproduct_relation = source('openaire', 'researchproduct') %}
{% if execute %}
  {% set researchproduct_col_names = adapter.get_columns_in_relation(researchproduct_relation) | map(attribute='name') | map('lower') | list %}
{% else %}
  {% set researchproduct_col_names = none %}
{% endif %}

-- ¿Qué atributos identifican la extracción de cada researchproduct del lote de OpenAIRE?
WITH source AS (
    SELECT
        id::text AS researchproduct_id,
        _filter_param::text AS _filter_param,
        _filter_value::text AS _filter_value,
        {{ safe_cast(
            researchproduct_relation,
            '_extract_datetime',
            'timestamp',
            alias='extract_datetime',
            col_names=researchproduct_col_names,
            default_sql='NULL'
        ) }},
        _load_datetime::timestamp AS load_datetime
    FROM {{ researchproduct_relation }}
),

-- ¿Qué eventos de extracción de researchproducts se cargan en el esquema ldg_openaire?
final AS (
    SELECT
        researchproduct_id,
        _filter_param,
        _filter_value,
        extract_datetime,
        load_datetime
    FROM source
)

SELECT *
FROM final
