-- ¿Qué componentes semánticos pueden extraerse de cada valor dc.relation?
WITH record_relation AS (
    SELECT
        relation.dc_relation,
        split_part(relation.dc_relation, '/', 3) AS relation_type,
        split_part(relation.dc_relation, '/', 4) AS identifier_type,
        NULLIF(
            REGEXP_REPLACE(
                relation.dc_relation,
                '^info:eu-repo/semantics/[^/]+/[^/]+/',
                ''
            ),
            ''
        ) AS identifier_value,
        link.record_hk,
        link.dc_relation_hk,
        link.record_relation_hk
    FROM {{ ref('link_oai_record_relation') }} AS link
    INNER JOIN {{ ref('hub_oai_relation') }} AS relation
        USING (dc_relation_hk)
),

-- ¿Qué relaciones entre records OAI y valores dc.relation expone el bridge?
final AS (
    SELECT
        dc_relation,
        relation_type,
        identifier_type,
        identifier_value,
        record_hk,
        dc_relation_hk,
        record_relation_hk
    FROM record_relation
)

SELECT *
FROM final
