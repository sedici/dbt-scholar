-- ¿Qué relaciones entre records OAI y sets conserva el Data Vault?
WITH record_set AS (
    SELECT
        link.record_hk,
        link.set_hk,
        link.record_set_hk
    FROM {{ ref('link_oai_record_set') }} AS link
),

-- ¿Qué relaciones entre records OAI y sets expone el bridge?
final AS (
    SELECT
        record_hk,
        set_hk,
        record_set_hk
    FROM record_set
)

SELECT *
FROM final
