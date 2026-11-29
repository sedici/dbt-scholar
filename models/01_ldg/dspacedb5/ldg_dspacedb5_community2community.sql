-- ¿Qué relaciones jerárquicas entre communities entrega el lote de DSpace 5?
WITH source AS (
  SELECT * FROM {{ source('dspacedb5', 'community2community') }}
),
-- ¿Qué contexto de procedencia, institución, extracción y carga corresponde al lote?
scope AS (
  SELECT source_label, institution_ror, base_url, extract_datetime, load_datetime
  FROM {{ ref('ldg_dspacedb5__scope') }}
),
-- ¿Cómo renombra y tipa landing la relación entre community padre y community hija?
renamed AS (
  SELECT
    id::bigint AS community_community_id,
    parent_comm_id::integer AS parent_comm_id,
    child_comm_id::integer AS child_comm_id
  FROM source
),
-- ¿Cómo representa el ghost record una relación jerárquica desconocida entre communities?
ghost_record AS (
  SELECT
    -1::bigint AS community_community_id,
    -1::integer AS parent_comm_id,
    -1::integer AS child_comm_id
),
-- ¿Qué relaciones jerárquicas reúnen el lote y el ghost record?
base AS (
  SELECT
    renamed.*
  FROM renamed
  UNION ALL
  SELECT
    ghost_record.*
  FROM ghost_record
),
-- ¿Qué relaciones entre community padre y community hija y su contexto de carga se cargan en el esquema ldg_dspacedb5?
final AS (
  SELECT
    base.community_community_id,
    base.parent_comm_id,
    base.child_comm_id,
    CASE WHEN base.community_community_id = -1 THEN '!UNKNOWN' ELSE scope.source_label END AS source_label,
    CASE WHEN base.community_community_id = -1 THEN '!UNKNOWN' ELSE scope.institution_ror END AS institution_ror,
    CASE WHEN base.community_community_id = -1 THEN '!UNKNOWN' ELSE scope.base_url END AS base_url,
    CASE WHEN base.community_community_id = -1 THEN '1900-01-01'::timestamp ELSE scope.extract_datetime END AS extract_datetime,
    CASE WHEN base.community_community_id = -1 THEN '1900-01-01'::timestamp ELSE scope.load_datetime END AS load_datetime
  FROM base
  CROSS JOIN scope
)

SELECT *
FROM final
