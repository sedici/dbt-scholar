-- ¿Qué valores dc.identifier están asociados con cada record OAI?
WITH record_identifier AS (
    SELECT
        identifier.dc_identifier,
        link.record_hk,
        link.dc_identifier_hk,
        link.record_identifier_hk
    FROM {{ ref('link_oai_record_identifier') }} AS link
    INNER JOIN {{ ref('hub_oai_identifier') }} AS identifier
        USING (dc_identifier_hk)
),

-- ¿Qué relaciones entre records OAI y valores dc.identifier expone el bridge?
final AS (
    SELECT
        dc_identifier,
        record_hk,
        dc_identifier_hk,
        record_identifier_hk
    FROM record_identifier
)

SELECT *
FROM final
