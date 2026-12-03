-- ¿Qué identidad, nombre y clasificación tiene cada set OAI?
WITH set_attributes AS (
    SELECT
        hub.set_id,
        satellite.set_name,
        hub.set_hk,
        CASE
            WHEN hub.set_id = '!UNKNOWN' THEN 'unknown'
            WHEN hub.set_id LIKE 'com\_%' ESCAPE '\' THEN 'community'
            WHEN hub.set_id LIKE 'col\_%' ESCAPE '\' THEN 'collection'
            WHEN hub.set_id = 'snrd' THEN 'harvest_set'
            ELSE 'other'
        END AS set_type
    FROM {{ ref('hub_oai_set') }} AS hub
    INNER JOIN {{ latest_satellite(ref('sat_oai_set'), 'set_hk', order_column='_load_datetime') }} AS satellite
        USING (set_hk)
),

-- ¿Qué atributos de cada set OAI expone la dimensión?
final AS (
    SELECT
        set_id,
        set_name,
        set_hk,
        set_type
    FROM set_attributes
)

SELECT *
FROM final
