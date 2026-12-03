{{ config(materialized='table') }}

-- ¿Cuál es la última extracción de cada record por repositorio e institución?
WITH latest_record_extraction AS {{ latest_satellite(
    ref('sat_oai_record__extract'),
    'record_hk, repository_identifier, institution_ror',
    order_column='extract_datetime, load_datetime'
) }},

-- ¿Qué contexto conserva la última extracción de cada record OAI?
final AS (
    SELECT
        record_hk,
        extract_cdk,
        extract_datetime,
        load_datetime,
        repository_identifier,
        institution_ror,
        source
    FROM latest_record_extraction
)

SELECT *
FROM final
