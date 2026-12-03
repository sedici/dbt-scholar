-- ¿Qué valores dc.subject están asociados con cada record OAI?
WITH record_subject AS (
    SELECT
        subject.dc_subject,
        link.record_hk,
        link.dc_subject_hk,
        link.record_subject_hk
    FROM {{ ref('link_oai_record_subject') }} AS link
    INNER JOIN {{ ref('hub_oai_subject') }} AS subject
        USING (dc_subject_hk)
),

-- ¿Qué relaciones entre records OAI y valores dc.subject expone el bridge?
final AS (
    SELECT
        dc_subject,
        record_hk,
        dc_subject_hk,
        record_subject_hk
    FROM record_subject
)

SELECT *
FROM final
