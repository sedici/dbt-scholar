-- ¿Qué atributos de cada record OAI se consideran para su enriquecimiento con OpenAIRE?
WITH oai_record AS (
    SELECT
        record_hk,
        record_id,
        title,
        publication_date,
        resource_type,
        resource_type_group,
        access_right,
        dc_identifier_uri AS institutional_uri,
        doi,
        subject_area,
        subject_subarea
    FROM {{ ref('conicet_oai_record_publication') }}
),

-- ¿Qué evidencia produjo la correspondencia exacta por identificador original?
match_evidence AS (
    SELECT
        record_hk,
        MIN(original_id) AS openaire_original_id,
        MAX(openaire_match_count) AS openaire_match_count,
        MIN(match_rule) AS openaire_match_rule
    FROM {{ ref('brg_conicet_publication_originalid') }}
    GROUP BY record_hk
),

-- ¿Qué correspondencias resolvieron un único researchproduct de OpenAIRE?
unique_match AS (
    SELECT
        record_hk,
        researchproduct_hk,
        researchproduct_id
    FROM {{ ref('brg_conicet_publication_originalid') }}
    WHERE is_unique_match
),

-- ¿Qué atributos aporta OpenAIRE para cada researchproduct relacionado?
openaire_researchproduct AS (
    SELECT
        researchproduct_hk,
        conicet_first_load_datetime AS openaire_first_load_datetime,
        conicet_last_load_datetime AS openaire_last_load_datetime,
        best_access_right AS openaire_access_right,
        best_access_right_uri AS openaire_access_right_uri,
        citation_class AS openaire_citation_class,
        citation_count AS openaire_citation_count
    FROM {{ ref('fct_conicet_openaire_researchproduct_publication') }}
),

-- ¿Qué atributos reúne cada record OAI con su evidencia y su correspondencia en OpenAIRE?
enriched AS (
    SELECT
        oai_record.record_id,
        oai_record.title,
        oai_record.publication_date,
        oai_record.resource_type,
        oai_record.resource_type_group,
        oai_record.access_right,
        oai_record.institutional_uri,
        oai_record.doi,
        oai_record.subject_area,
        oai_record.subject_subarea,
        COALESCE(match_evidence.openaire_match_count, 0)
            AS openaire_match_count,
        match_evidence.openaire_match_rule,
        match_evidence.openaire_original_id,
        unique_match.researchproduct_id AS openaire_researchproduct_id,
        openaire_researchproduct.openaire_first_load_datetime,
        openaire_researchproduct.openaire_last_load_datetime,
        openaire_researchproduct.openaire_last_load_datetime::date
            AS openaire_load_date,
        openaire_researchproduct.openaire_access_right,
        openaire_researchproduct.openaire_access_right_uri,
        openaire_researchproduct.openaire_citation_class,
        openaire_researchproduct.openaire_citation_count
    FROM oai_record
    LEFT JOIN match_evidence USING (record_hk)
    LEFT JOIN unique_match USING (record_hk)
    LEFT JOIN openaire_researchproduct USING (researchproduct_hk)
),

-- ¿Cómo se interpretan la correspondencia y la disponibilidad de citas?
classified AS (
    SELECT
        record_id,
        title,
        publication_date,
        resource_type,
        resource_type_group,
        access_right,
        institutional_uri,
        doi,
        subject_area,
        subject_subarea,
        CASE
            WHEN openaire_match_count = 1
                THEN 'CON CORRESPONDENCIA ÚNICA'
            WHEN openaire_match_count > 1
                THEN 'CORRESPONDENCIA AMBIGUA'
            ELSE 'SIN CORRESPONDENCIA EXACTA'
        END AS match_status,
        openaire_match_count = 1 AS matched_by_unique_original_id,
        openaire_match_count,
        openaire_match_rule,
        openaire_original_id,
        openaire_researchproduct_id,
        openaire_first_load_datetime,
        openaire_last_load_datetime,
        openaire_load_date,
        openaire_access_right,
        openaire_access_right_uri,
        openaire_citation_class,
        openaire_citation_count IS NOT NULL AS has_openaire_citation_data,
        CASE
            WHEN openaire_match_count <> 1
                THEN 'SIN CORRESPONDENCIA ÚNICA'
            WHEN openaire_citation_count IS NULL
                THEN 'SIN DATOS DE CITAS'
            WHEN openaire_citation_count = 0
                THEN 'SIN CITAS REGISTRADAS'
            ELSE 'CON CITAS REGISTRADAS'
        END AS openaire_citation_status,
        1::integer AS publication_count,
        CASE WHEN openaire_match_count = 1 THEN 1 ELSE 0 END
            AS matched_publication_count,
        CASE
            WHEN openaire_match_count = 1
             AND openaire_citation_count IS NOT NULL
                THEN 1
            ELSE 0
        END AS publication_with_citation_data_count,
        CASE
            WHEN openaire_match_count = 1
             AND openaire_citation_count > 0
                THEN 1
            ELSE 0
        END AS cited_publication_count,
        openaire_citation_count
    FROM enriched
),

-- ¿Qué representación de cada record OAI enriquecido con OpenAIRE se carga en analytics_conicet?
final AS (
    SELECT
        record_id,
        title,
        publication_date,
        resource_type,
        resource_type_group,
        access_right,
        institutional_uri,
        doi,
        subject_area,
        subject_subarea,
        match_status,
        matched_by_unique_original_id,
        openaire_match_count,
        openaire_match_rule,
        openaire_original_id,
        openaire_researchproduct_id,
        openaire_first_load_datetime,
        openaire_last_load_datetime,
        openaire_load_date,
        openaire_access_right,
        openaire_access_right_uri,
        openaire_citation_class,
        has_openaire_citation_data,
        openaire_citation_status,
        publication_count,
        matched_publication_count,
        publication_with_citation_data_count,
        cited_publication_count,
        openaire_citation_count
    FROM classified
)

SELECT *
FROM final
