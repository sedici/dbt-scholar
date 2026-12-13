-- ¿Qué researchproducts se recuperaron mediante relOrganizationId para el ROR de CONICET?
WITH conicet_extraction AS (
    SELECT
        researchproduct_hk,
        _filter_value AS organization_ror,
        MIN(extract_datetime) AS conicet_first_extract_datetime,
        MAX(extract_datetime) AS conicet_last_extract_datetime,
        MIN(load_datetime) AS conicet_first_load_datetime,
        MAX(load_datetime) AS conicet_last_load_datetime
    FROM {{ ref('fct_openaire_researchproduct_extraction') }}
    WHERE _filter_param = 'relOrganizationId'
      AND _filter_value = 'https://ror.org/03cqe8w59'
    GROUP BY researchproduct_hk, _filter_value
),

-- ¿Qué hecho de publicación de cada researchproduct del corpus institucional se carga en dm_conicet?
final AS (
    SELECT
        fct.researchproduct_hk,
        fct.researchproduct_id,
        conicet_extraction.organization_ror,
        conicet_extraction.conicet_first_extract_datetime,
        conicet_extraction.conicet_last_extract_datetime,
        conicet_extraction.conicet_first_load_datetime,
        conicet_extraction.conicet_last_load_datetime,

        fct.publication_date,
        fct.embargo_end_date,
        fct.type,
        fct.type_uri,
        fct.main_title,
        fct.language_code,
        fct.language_label,
        fct.publisher,

        fct.best_access_right,
        fct.best_access_right_uri,
        fct.publicly_funded,
        fct.is_green,
        fct.is_in_diamond_journal,

        fct.downloads,
        fct.views,

        fct.citation_class,
        fct.citation_count,
        fct.impulse,
        fct.impulse_class,
        fct.influence,
        fct.influence_class,
        fct.popularity,
        fct.popularity_class,

        fct.has_publication_date,

        fct.has_arxiv,
        fct.has_single_arxiv,
        fct.arxiv_count,

        fct.has_doi,
        fct.has_single_doi,
        fct.doi_count,

        fct.has_handle,
        fct.has_single_handle,
        fct.handle_count,

        fct.has_mag,
        fct.has_single_mag,
        fct.mag_count,

        fct.has_pmb,
        fct.has_single_pmb,
        fct.pmb_count,

        fct.has_pmc,
        fct.has_single_pmc,
        fct.pmc_count,

        fct.has_pmid,
        fct.has_single_pmid,
        fct.pmid_count

    FROM {{ ref('fct_openaire_researchproduct_publication') }} AS fct
    INNER JOIN conicet_extraction USING (researchproduct_hk)
)

SELECT *
FROM final
