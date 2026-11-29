-- ¿Qué registros de collection entrega el lote de DSpace 5?
WITH source AS (
  SELECT * FROM {{ source('dspacedb5', 'collection') }}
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
-- ¿Cómo renombra y tipa landing los atributos de collection?
renamed AS (
  SELECT
    collection_id::bigint AS collection_id,
    logo_bitstream_id::bigint AS logo_bitstream_id,
    template_item_id::integer AS template_item_id,
    workflow_step_1::integer AS workflow_step_1,
    workflow_step_2::integer AS workflow_step_2,
    workflow_step_3::integer AS workflow_step_3,
    submitter::integer AS submitter,
    admin::integer AS admin
  FROM source
),
-- ¿Cómo representa el ghost record una collection desconocida?
ghost_record AS (
  SELECT
    -1::bigint AS collection_id,
    -1::bigint AS logo_bitstream_id,
    -1::integer AS template_item_id,
    -1::integer AS workflow_step_1,
    -1::integer AS workflow_step_2,
    -1::integer AS workflow_step_3,
    -1::integer AS submitter,
    -1::integer AS admin
),

-- ¿Qué registros reúnen las collections del lote y el ghost record?
base AS (
  SELECT
    renamed.*
  FROM renamed
  UNION ALL
  SELECT
    ghost_record.*
  FROM ghost_record
),

-- ¿Qué registros de collection y su contexto de carga se cargan en el esquema ldg_dspacedb5?
final AS (
  SELECT
    base.collection_id,
    base.logo_bitstream_id,
    base.template_item_id,
    base.workflow_step_1,
    base.workflow_step_2,
    base.workflow_step_3,
    base.submitter,
    base.admin,
    CASE WHEN base.collection_id = -1 THEN '!UNKNOWN' ELSE scope.source_label END AS source_label,
    CASE WHEN base.collection_id = -1 THEN '!UNKNOWN' ELSE scope.institution_ror END AS institution_ror,
    CASE WHEN base.collection_id = -1 THEN '!UNKNOWN' ELSE scope.base_url END AS base_url,
    CASE WHEN base.collection_id = -1 THEN '1900-01-01'::timestamp ELSE scope.extract_datetime END AS extract_datetime,
    CASE WHEN base.collection_id = -1 THEN '1900-01-01'::timestamp ELSE scope.load_datetime END AS load_datetime
  FROM base
  CROSS JOIN scope
)

SELECT *
FROM final
