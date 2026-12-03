-- ¿Qué valores dc.right están asociados con cada record OAI?
WITH record_right AS (
    SELECT
        rights.dc_right,
        link.record_hk,
        link.dc_right_hk,
        link.record_right_hk
    FROM {{ ref('link_oai_record_right') }} AS link
    INNER JOIN {{ ref('hub_oai_right') }} AS rights
        USING (dc_right_hk)
),

-- ¿Qué relaciones entre records OAI y valores dc.right expone el bridge?
final AS (
    SELECT
        dc_right,
        record_hk,
        dc_right_hk,
        record_right_hk
    FROM record_right
)

SELECT *
FROM final
