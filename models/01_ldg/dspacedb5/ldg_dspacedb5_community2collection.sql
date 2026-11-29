-- ¿Qué relaciones entre community y collection entrega el lote de DSpace 5?
WITH source AS (
  SELECT * FROM {{ source('dspacedb5', 'community2collection') }}
),
-- ¿Qué contexto de procedencia, institución, extracción y carga corresponde al lote?
scope AS (
  SELECT source_label, institution_ror, base_url, extract_datetime, load_datetime
  FROM {{ ref('ldg_dspacedb5__scope') }}
),
-- ¿Cómo renombra y tipa landing la relación entre community y collection?
renamed AS (
  SELECT
    id::bigint AS community_collection_id,
    community_id::integer AS community_id,
    collection_id::integer AS collection_id
  FROM source
),
-- ¿Cómo representa el ghost record una relación desconocida entre community y collection?
ghost_record AS (
  SELECT
    -1::bigint AS community_collection_id,
    -1::integer AS community_id,
    -1::integer AS collection_id
),
-- ¿Qué relaciones reúnen el lote y el ghost record?
base AS (
  SELECT
    renamed.*
  FROM renamed
  UNION ALL
  SELECT
    ghost_record.*
  FROM ghost_record
),
-- ¿Qué relaciones entre community y collection y su contexto de carga se cargan en el esquema ldg_dspacedb5?
final AS (
  SELECT
    base.community_collection_id,
    base.community_id,
    base.collection_id,
    CASE WHEN base.community_collection_id = -1 THEN '!UNKNOWN' ELSE scope.source_label END AS source_label,
    CASE WHEN base.community_collection_id = -1 THEN '!UNKNOWN' ELSE scope.institution_ror END AS institution_ror,
    CASE WHEN base.community_collection_id = -1 THEN '!UNKNOWN' ELSE scope.base_url END AS base_url,
    CASE WHEN base.community_collection_id = -1 THEN '1900-01-01'::timestamp ELSE scope.extract_datetime END AS extract_datetime,
    CASE WHEN base.community_collection_id = -1 THEN '1900-01-01'::timestamp ELSE scope.load_datetime END AS load_datetime
  FROM base
  CROSS JOIN scope
)

SELECT *
FROM final
