{{ config(
    materialized='incremental',
    unique_key='extract_cdk',
    incremental_strategy='delete+insert',
    on_schema_change='fail'
) }}

-- ¿Qué eventos de extracción se registraron para cada record OAI vigente?
WITH record_extraction AS (
    SELECT
        extraction.extract_cdk,
        record.record_id,
        extraction.extract_datetime,
        extraction.load_datetime,
        extraction.repository_identifier,
        extraction.institution_ror,
        extraction.source,
        extraction.record_hk
    FROM {{ ref('sat_oai_record__extract') }} AS extraction
    INNER JOIN {{ ref('latest_sat_oai_record') }} AS record
        USING (record_hk)
    {% if is_incremental() %}
    WHERE extraction.load_datetime > (
        SELECT COALESCE(MAX(load_datetime), '1900-01-01'::timestamp)
        FROM {{ this }}
    )
    {% endif %}
),

-- ¿Qué atributos de cada evento de extracción OAI expone la fact?
final AS (
    SELECT
        extract_cdk,
        record_id,
        extract_datetime,
        load_datetime,
        repository_identifier,
        institution_ror,
        source,
        record_hk
    FROM record_extraction
)

SELECT *
FROM final
