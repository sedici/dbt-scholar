-- ¿Qué relaciones entre bundle y bitstream entrega el lote de DSpace 5?
WITH source AS (
  SELECT * FROM {{ source('dspacedb5', 'bundle2bitstream') }}
),
-- ¿Qué contexto de procedencia, institución, extracción y carga corresponde al lote?
scope AS (
  SELECT source_label, institution_ror, base_url, extract_datetime, load_datetime
  FROM {{ ref('ldg_dspacedb5__scope') }}
),
-- ¿Cómo renombra y tipa landing la relación entre bundle y bitstream?
renamed AS (
  SELECT
    id::bigint AS id,
    bundle_id::integer AS bundle_id,
    bitstream_id::integer AS bitstream_id,
    bitstream_order::integer AS bitstream_order
  FROM source
),
-- ¿Cómo representa el ghost record una relación desconocida entre bundle y bitstream?
ghost_record AS (
  SELECT
    -1::bigint AS id,
    -1::integer AS bundle_id,
    -1::integer AS bitstream_id,
    -1::integer AS bitstream_order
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
-- ¿Qué relaciones entre bundle y bitstream y su contexto de carga se cargan en el esquema ldg_dspacedb5?
final AS (
  SELECT
    base.id,
    base.bundle_id,
    base.bitstream_id,
    base.bitstream_order,
    CASE WHEN base.id = -1 THEN '!UNKNOWN' ELSE scope.source_label END AS source_label,
    CASE WHEN base.id = -1 THEN '!UNKNOWN' ELSE scope.institution_ror END AS institution_ror,
    CASE WHEN base.id = -1 THEN '!UNKNOWN' ELSE scope.base_url END AS base_url,
    CASE WHEN base.id = -1 THEN '1900-01-01'::timestamp ELSE scope.extract_datetime END AS extract_datetime,
    CASE WHEN base.id = -1 THEN '1900-01-01'::timestamp ELSE scope.load_datetime END AS load_datetime
  FROM base
  CROSS JOIN scope
)

SELECT *
FROM final
