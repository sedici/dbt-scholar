-- ¿Qué valores dc.description están asociados con cada record OAI?
WITH record_description AS (
    SELECT
        description.dc_description,
        link.record_hk,
        link.dc_description_hk,
        link.record_description_hk
    FROM {{ ref('link_oai_record_description') }} AS link
    INNER JOIN {{ ref('hub_oai_description') }} AS description
        USING (dc_description_hk)
),

-- ¿Qué relaciones entre records OAI y valores dc.description expone el bridge?
final AS (
    SELECT
        dc_description,
        record_hk,
        dc_description_hk,
        record_description_hk
    FROM record_description
)

SELECT *
FROM final
