{{ config(
    indexes=[
        {'columns': ['metadata_value_id'], 'unique': true},
        {'columns': ['sedici_community_id', 'publication_year']},
        {'columns': ['affiliation_status']},
        {'columns': ['voc_person_node_id']}
    ],
    post_hook=["analyze {{ this }}"]
) }}

-- ¿Qué atributos describen las publicaciones del universo de revistas?
WITH revista_publication AS (
    SELECT
        base.item_id,
        base.in_archive,
        base.withdrawn,
        base.discoverable,
        base.handle,
        base.item_url AS publication_url,
        base.item_title AS publication_title,
        base.dc_type,
        base.sedici_subtype,
        base.publication_date,
        base.publication_year,
        base.sedici_community_id,
        base.sedici_community_title,
        base.owning_root_community_title,
        base.owning_community_path_ids,
        base.owning_community_path_titles
    FROM {{ ref('fct_unlp_sedici_revista_publicacion') }} AS base
),

-- ¿Qué autorías declaradas pueden vincularse con una autoridad de VOC SEDICI?
authorship AS (
    SELECT
        revista_publication.*,
        author.author_id,
        author.author_identity_basis,
        author.metadata_value_id,
        author.author_name,
        author.author_place,
        author.authority,
        author.has_authority_control,
        identity.voc_person_node_id,
        COALESCE(identity.has_voc_match, FALSE) AS has_voc_match,
        identity.voc_person_url
    FROM revista_publication
    INNER JOIN {{ ref('brg_unlp_sedici_revista_publicacion_autor') }} AS author
        USING (item_id)
    LEFT JOIN {{ ref('dim_unlp_author') }} AS identity
        ON identity.authority = author.authority
),

-- ¿Qué afiliaciones estaban vigentes para cada autoría al publicarse el ítem?
affiliation_stats AS (
    SELECT
        author.item_id,
        author.metadata_value_id,
        COUNT(DISTINCT affiliation.institution_node_id) FILTER (
            WHERE affiliation.is_unlp_affiliation IS TRUE
        )::integer AS unlp_institution_count,
        COUNT(DISTINCT affiliation.institution_node_id) FILTER (
            WHERE affiliation.is_unlp_affiliation IS FALSE
        )::integer AS external_institution_count
    FROM authorship AS author
    LEFT JOIN {{ ref('fct_unlp_author_affiliation') }} AS affiliation
        ON affiliation.authority = author.authority
       AND (affiliation.valid_from IS NULL OR affiliation.valid_from <= author.publication_date)
       AND (affiliation.valid_to IS NULL OR affiliation.valid_to >= author.publication_date)
    GROUP BY author.item_id, author.metadata_value_id
),

-- ¿Cómo se clasifica la afiliación de cada autoría de una publicación de revista?
final AS (
    SELECT
        author.item_id,
        author.author_id,
        author.author_identity_basis,
        author.metadata_value_id,
        author.author_name,
        author.author_place,
        author.handle,
        author.publication_url,
        author.publication_title,
        author.dc_type,
        author.sedici_subtype,
        author.publication_date,
        author.publication_year,
        author.sedici_community_id,
        author.sedici_community_title,
        author.owning_root_community_title,
        author.owning_community_path_ids,
        author.owning_community_path_titles,
        author.in_archive,
        author.withdrawn,
        author.discoverable,
        author.authority,
        author.has_authority_control,
        author.voc_person_node_id,
        author.has_voc_match,
        author.voc_person_url,
        CASE
            WHEN affiliation.unlp_institution_count > 0 THEN 'unlp'
            WHEN affiliation.external_institution_count > 0 THEN 'external'
            ELSE 'unknown'
        END::text AS affiliation_status,
        CASE
            WHEN affiliation.unlp_institution_count > 0 THEN 'voc_unlp_affiliation'
            WHEN affiliation.external_institution_count > 0 THEN 'voc_external_affiliation'
            WHEN NOT author.has_voc_match THEN 'no_voc_match'
            ELSE 'voc_without_dated_affiliation'
        END::text AS affiliation_evidence,
        affiliation.unlp_institution_count,
        affiliation.external_institution_count
    FROM authorship AS author
    INNER JOIN affiliation_stats AS affiliation
        USING (item_id, metadata_value_id)
)

SELECT *
FROM final
