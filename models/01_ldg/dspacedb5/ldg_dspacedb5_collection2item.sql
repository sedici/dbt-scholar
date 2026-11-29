-- ¿Qué relaciones entre collection e item entrega el lote de DSpace 5?
WITH source AS (
  SELECT * FROM {{ source('dspacedb5', 'collection2item') }}
),
-- ¿Qué contexto de procedencia, institución, extracción y carga corresponde al lote?
scope AS (
  SELECT source_label, institution_ror, base_url, extract_datetime, load_datetime
  FROM {{ ref('ldg_dspacedb5__scope') }}
),
-- ¿Cómo renombra y tipa landing la relación entre collection e item?
renamed AS (
  SELECT
    id::bigint AS collection_item_id,
    collection_id::integer AS collection_id,
    item_id::integer AS item_id
  FROM source
),
-- ¿Cómo representa el ghost record una relación desconocida entre collection e item?
ghost_record AS (
  SELECT
    -1::bigint AS collection_item_id,
    -1::integer AS collection_id,
    -1::integer AS item_id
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
-- ¿Qué relaciones entre collection e item y su contexto de carga se cargan en el esquema ldg_dspacedb5?
final AS (
  SELECT
    base.collection_item_id,
    base.collection_id,
    base.item_id,
    CASE WHEN base.collection_item_id = -1 THEN '!UNKNOWN' ELSE scope.source_label END AS source_label,
    CASE WHEN base.collection_item_id = -1 THEN '!UNKNOWN' ELSE scope.institution_ror END AS institution_ror,
    CASE WHEN base.collection_item_id = -1 THEN '!UNKNOWN' ELSE scope.base_url END AS base_url,
    CASE WHEN base.collection_item_id = -1 THEN '1900-01-01'::timestamp ELSE scope.extract_datetime END AS extract_datetime,
    CASE WHEN base.collection_item_id = -1 THEN '1900-01-01'::timestamp ELSE scope.load_datetime END AS load_datetime
  FROM base
  CROSS JOIN scope
)

SELECT *
FROM final
