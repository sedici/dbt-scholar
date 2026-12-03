-- ¿Qué valores dc.type están asociados con cada record OAI?
WITH record_type AS (
    SELECT
        type_value.dc_type,
        link.record_hk,
        link.dc_type_hk,
        link.record_type_hk
    FROM {{ ref('link_oai_record_type') }} AS link
    INNER JOIN {{ ref('hub_oai_type') }} AS type_value
        USING (dc_type_hk)
),

-- ¿Qué relaciones entre records OAI y valores dc.type expone el bridge?
final AS (
    SELECT
        dc_type,
        record_hk,
        dc_type_hk,
        record_type_hk
    FROM record_type
)

SELECT *
FROM final
