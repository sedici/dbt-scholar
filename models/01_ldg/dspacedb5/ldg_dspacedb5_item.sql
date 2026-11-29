-- ¿Qué registros de item entrega el lote de DSpace 5?
WITH source AS (
  SELECT * FROM {{ source('dspacedb5', 'item') }}
),
-- ¿Qué contexto de procedencia, institución, extracción y carga corresponde al lote?
scope AS (
  SELECT
    source_label,
    institution_ror,
    base_url,
    extract_datetime,
    load_datetime
  FROM {{ ref('ldg_dspacedb5__scope') }}
),
-- ¿Cómo renombra y tipa landing los atributos de item?
renamed AS (
  SELECT
    item_id::integer AS item_id,
    submitter_id::integer AS submitter_id,
    in_archive::boolean AS in_archive,
    withdrawn::boolean AS withdrawn,
    last_modified::timestamp AS last_modified,
    owning_collection::integer AS owning_collection,
    discoverable::boolean AS discoverable
  FROM source
),
-- ¿Cómo representa el ghost record un item desconocido?
ghost_record AS (
  SELECT
    -1::integer AS item_id,
    -1::integer AS submitter_id,
    false::boolean AS in_archive,
    false::boolean AS withdrawn,
    '1900-01-01'::timestamp AS last_modified,
    -1::integer AS owning_collection,
    false::boolean AS discoverable
),
-- ¿Qué registros reúnen los items del lote y el ghost record?
base AS (
  SELECT
    renamed.*
  FROM renamed
  UNION ALL
  SELECT
    ghost_record.*
  FROM ghost_record
),
-- ¿Qué registros de item y su contexto de carga se cargan en el esquema ldg_dspacedb5?
final AS (
  SELECT
    base.item_id,
    base.submitter_id,
    base.in_archive,
    base.withdrawn,
    base.last_modified,
    base.owning_collection,
    base.discoverable,
    CASE WHEN base.item_id = -1 THEN '!UNKNOWN' ELSE scope.source_label END AS source_label,
    CASE WHEN base.item_id = -1 THEN '!UNKNOWN' ELSE scope.institution_ror END AS institution_ror,
    CASE WHEN base.item_id = -1 THEN '!UNKNOWN' ELSE scope.base_url END AS base_url,
    CASE WHEN base.item_id = -1 THEN '1900-01-01'::timestamp ELSE scope.extract_datetime END AS extract_datetime,
    CASE WHEN base.item_id = -1 THEN '1900-01-01'::timestamp ELSE scope.load_datetime END AS load_datetime
  FROM base
  CROSS JOIN scope
)

SELECT *
FROM final
