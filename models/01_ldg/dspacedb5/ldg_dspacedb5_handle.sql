-- ¿Qué registros de handle entrega el lote de DSpace 5?
WITH source AS (
  SELECT * FROM {{ source('dspacedb5', 'handle') }}
),
-- ¿Qué contexto de procedencia, institución, extracción y carga corresponde al lote?
scope AS (
  SELECT source_label, institution_ror, base_url, extract_datetime, load_datetime
  FROM {{ ref('ldg_dspacedb5__scope') }}
),
-- ¿Cómo renombra y tipa landing los atributos de handle y su recurso DSpace 5?
renamed AS (
  SELECT
    handle_id::bigint AS handle_id,
    handle::text AS handle,
    resource_type_id::integer AS resource_type_id,
    resource_id::integer AS resource_id
  FROM source
),
-- ¿Cómo representa el ghost record un handle desconocido?
ghost_record AS (
  SELECT
    -1::bigint AS handle_id,
    '!UNKNOWN'::text AS handle,
    -1::integer AS resource_type_id,
    -1::integer AS resource_id
),
-- ¿Qué registros reúnen los handles del lote y el ghost record?
base AS (
  SELECT
    renamed.*
  FROM renamed
  UNION ALL
  SELECT
    ghost_record.*
  FROM ghost_record
),
-- ¿Qué registros de handle y su contexto de carga se cargan en el esquema ldg_dspacedb5?
final AS (
  SELECT
    base.handle_id,
    base.handle,
    base.resource_type_id,
    base.resource_id,
    CASE WHEN base.handle_id = -1 THEN '!UNKNOWN' ELSE scope.source_label END AS source_label,
    CASE WHEN base.handle_id = -1 THEN '!UNKNOWN' ELSE scope.institution_ror END AS institution_ror,
    CASE WHEN base.handle_id = -1 THEN '!UNKNOWN' ELSE scope.base_url END AS base_url,
    CASE WHEN base.handle_id = -1 THEN '1900-01-01'::timestamp ELSE scope.extract_datetime END AS extract_datetime,
    CASE WHEN base.handle_id = -1 THEN '1900-01-01'::timestamp ELSE scope.load_datetime END AS load_datetime
  FROM base
  CROSS JOIN scope
)

SELECT *
FROM final
