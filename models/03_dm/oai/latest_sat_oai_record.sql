{{ config(materialized='table') }}

-- ¿Cuál es la última observación disponible de cada record OAI?
WITH latest_record AS {{ latest_satellite(ref('sat_oai_record'), 'record_hk', order_column='_load_datetime') }},

-- ¿Qué atributos escalares de la última observación conserva cada record OAI?
final AS (
    SELECT
        record_hk,
        record_id,
        title,
        date_issued,
        _context,
        _load_datetime AS load_datetime,
        source
    FROM latest_record
)

SELECT *
FROM final
