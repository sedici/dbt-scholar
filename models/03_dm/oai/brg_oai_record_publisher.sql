-- ¿Qué valores dc.publisher están asociados con cada record OAI?
WITH record_publisher AS (
    SELECT
        publisher.dc_publisher,
        link.record_hk,
        link.dc_publisher_hk,
        link.record_publisher_hk
    FROM {{ ref('link_oai_record_publisher') }} AS link
    INNER JOIN {{ ref('hub_oai_publisher') }} AS publisher
        USING (dc_publisher_hk)
),

-- ¿Qué relaciones entre records OAI y valores dc.publisher expone el bridge?
final AS (
    SELECT
        dc_publisher,
        record_hk,
        dc_publisher_hk,
        record_publisher_hk
    FROM record_publisher
)

SELECT *
FROM final
