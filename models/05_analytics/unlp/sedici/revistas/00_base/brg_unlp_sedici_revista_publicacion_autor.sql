{{ config(
    materialized='table',
    indexes=[
        {'columns': ['metadata_value_id'], 'unique': true},
        {'columns': ['item_id']},
        {'columns': ['authority']},
        {'columns': ['sedici_community_id', 'publication_year']}
    ],
    post_hook=["analyze {{ this }}"]
) }}

-- ¿Qué autorías personales corresponden a publicaciones de revistas?
WITH publication_author AS (
    SELECT
        publication.item_id,
        author.metadata_value_id,
        author.author_name,
        author.author_name_raw,
        author.author_place,
        author.authority,
        author.has_authority_control,
        publication.sedici_community_id,
        publication.sedici_community_title,
        publication.publication_date,
        publication.publication_year
    FROM {{ ref('fct_unlp_sedici_revista_publicacion') }} AS publication
    INNER JOIN {{ ref('brg_unlp_sedicidb_item_author') }} AS author
        USING (item_id)
    WHERE author.author_role = 'creator_person'
      AND author.author_type = 'person'
),

-- ¿Cómo se identifica analíticamente cada autor observado en publicaciones de revistas?
identified_author AS (
    SELECT
        MD5(
            CASE
                WHEN authority IS NOT NULL THEN 'authority||' || authority
                ELSE 'name||person||' || LOWER(author_name)
            END
        ) AS author_id,
        CASE
            WHEN authority IS NOT NULL THEN 'authority'
            ELSE 'normalized_name'
        END::text AS author_identity_basis,
        publication_author.*
    FROM publication_author
),

-- ¿Qué publicaciones de revistas se relacionan con qué autorías declaradas?
final AS (
    SELECT
        author_id,
        author_identity_basis,
        item_id,
        metadata_value_id,
        author_name,
        author_name_raw,
        author_place,
        authority,
        has_authority_control,
        sedici_community_id,
        sedici_community_title,
        publication_date,
        publication_year
    FROM identified_author
)

SELECT *
FROM final
