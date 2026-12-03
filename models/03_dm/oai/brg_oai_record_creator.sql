-- ¿Qué valores dc.creator están asociados con cada record OAI?
WITH record_creator AS (
    SELECT
        creator.dc_creator,
        link.record_hk,
        link.dc_creator_hk,
        link.record_creator_hk
    FROM {{ ref('link_oai_record_creator') }} AS link
    INNER JOIN {{ ref('hub_oai_creator') }} AS creator
        USING (dc_creator_hk)
),

-- ¿Qué relaciones entre records OAI y valores dc.creator expone el bridge?
final AS (
    SELECT
        dc_creator,
        record_hk,
        dc_creator_hk,
        record_creator_hk
    FROM record_creator
)

SELECT *
FROM final
