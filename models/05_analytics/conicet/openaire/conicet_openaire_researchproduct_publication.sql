-- ¿Qué atributos describen la publicación de cada researchproduct del corpus institucional de CONICET?
WITH researchproduct_publication AS (
    SELECT
        researchproduct_hk,
        researchproduct_id,
        organization_ror,
        conicet_first_extract_datetime,
        conicet_last_extract_datetime,
        conicet_first_load_datetime,
        conicet_last_load_datetime,

        publication_date,
        EXTRACT(YEAR FROM publication_date)::integer AS publication_year,
        embargo_end_date,
        type AS researchproduct_type,
        type_uri AS researchproduct_type_uri,
        main_title,
        language_code,
        language_label,
        publisher,

        best_access_right AS access_right,
        best_access_right_uri AS access_right_uri,
        publicly_funded,
        is_green,
        is_in_diamond_journal,

        downloads,
        views,
        citation_class,
        citation_count,
        impulse,
        impulse_class,
        influence,
        influence_class,
        popularity,
        popularity_class,

        has_publication_date,

        has_arxiv,
        has_single_arxiv,
        arxiv_count,
        has_doi,
        has_single_doi,
        doi_count,
        has_handle,
        has_single_handle,
        handle_count,
        has_mag,
        has_single_mag,
        mag_count,
        has_pmb,
        has_single_pmb,
        pmb_count,
        has_pmc,
        has_single_pmc,
        pmc_count,
        has_pmid,
        has_single_pmid,
        pmid_count,

        1::integer AS publication_count
    FROM {{ ref('fct_conicet_openaire_researchproduct_publication') }}
),

-- ¿Qué representación de la publicación de cada researchproduct se carga en analytics_conicet?
final AS (
    SELECT
        researchproduct_hk,
        researchproduct_id,
        organization_ror,
        conicet_first_extract_datetime,
        conicet_last_extract_datetime,
        conicet_first_load_datetime,
        conicet_last_load_datetime,

        publication_date,
        publication_year,
        embargo_end_date,
        researchproduct_type,
        researchproduct_type_uri,
        main_title,
        language_code,
        language_label,
        publisher,

        access_right,
        access_right_uri,
        publicly_funded,
        is_green,
        is_in_diamond_journal,

        downloads,
        views,
        citation_class,
        citation_count,
        impulse,
        impulse_class,
        influence,
        influence_class,
        popularity,
        popularity_class,

        has_publication_date,

        has_arxiv,
        has_single_arxiv,
        arxiv_count,
        has_doi,
        has_single_doi,
        doi_count,
        has_handle,
        has_single_handle,
        handle_count,
        has_mag,
        has_single_mag,
        mag_count,
        has_pmb,
        has_single_pmb,
        pmb_count,
        has_pmc,
        has_single_pmc,
        pmc_count,
        has_pmid,
        has_single_pmid,
        pmid_count,

        publication_count
    FROM researchproduct_publication
)

SELECT *
FROM final
