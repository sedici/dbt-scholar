-- ¿Qué valores dc.format están asociados con cada record OAI?
WITH record_format AS (
    SELECT
        format.dc_format,
        link.record_hk,
        link.dc_format_hk,
        link.record_format_hk
    FROM {{ ref('link_oai_record_format') }} AS link
    INNER JOIN {{ ref('hub_oai_format') }} AS format
        USING (dc_format_hk)
),

-- ¿Qué relaciones entre records OAI y valores dc.format expone el bridge?
final AS (
    SELECT
        dc_format,
        record_hk,
        dc_format_hk,
        record_format_hk
    FROM record_format
)

SELECT *
FROM final
