-- ¿Qué valores dc.language están asociados con cada record OAI?
WITH record_language AS (
    SELECT
        language.dc_language,
        link.record_hk,
        link.dc_language_hk,
        link.record_language_hk
    FROM {{ ref('link_oai_record_language') }} AS link
    INNER JOIN {{ ref('hub_oai_language') }} AS language
        USING (dc_language_hk)
),

-- ¿Qué relaciones entre records OAI y valores dc.language expone el bridge?
final AS (
    SELECT
        dc_language,
        record_hk,
        dc_language_hk,
        record_language_hk
    FROM record_language
)

SELECT *
FROM final
