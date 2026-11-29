-- ¿Qué contexto de procedencia, institución, extracción y carga recibe dbt desde Kedro?
WITH extract_context AS (
    SELECT
        base_url::text AS base_url,
        source_label::text AS source_label,
        institution_ror::text AS institution_ror,
        extract_datetime::timestamp AS extract_datetime,
        load_datetime::timestamp AS load_datetime
    FROM {{ source('dspacedb5', 'extract_context') }}
),

-- ¿Qué contexto compartido por las tablas del snapshot DSpace 5 se carga en el esquema ldg_dspacedb5?
final AS (
    SELECT
        base_url,
        source_label,
        institution_ror,
        extract_datetime,
        load_datetime
    FROM extract_context
)

SELECT *
FROM final
