-- ¿Qué registros de metadata schema entrega el lote de DSpace 5?
WITH source AS (
  SELECT * FROM {{ source('dspacedb5', 'metadataschemaregistry') }}
),
-- ¿Qué contexto de procedencia, institución, extracción y carga corresponde al lote?
scope AS (
  SELECT source_label, institution_ror, base_url, extract_datetime, load_datetime
  FROM {{ ref('ldg_dspacedb5__scope') }}
),
-- ¿Cómo renombra y tipa landing los atributos de metadata schema?
renamed AS (
  SELECT
    metadata_schema_id::bigint AS metadata_schema_id,
    namespace::text AS namespace,
    short_id::text AS short_id
  FROM source
),
-- ¿Cómo representa el ghost record un metadata schema desconocido?
ghost_record AS (
  SELECT
    -1::bigint AS metadata_schema_id,
    '!UNKNOWN'::text AS namespace,
    '!UNKNOWN'::text AS short_id
),
-- ¿Qué registros reúnen los metadata schemas del lote y el ghost record?
base AS (
  SELECT
    renamed.*
  FROM renamed
  UNION ALL
  SELECT
    ghost_record.*
  FROM ghost_record
),
-- ¿Qué registros de metadata schema y su contexto de carga se cargan en el esquema ldg_dspacedb5?
final AS (
  SELECT
    base.metadata_schema_id,
    base.namespace,
    base.short_id,
    CASE WHEN base.metadata_schema_id = -1 THEN '!UNKNOWN' ELSE scope.source_label END AS source_label,
    CASE WHEN base.metadata_schema_id = -1 THEN '!UNKNOWN' ELSE scope.institution_ror END AS institution_ror,
    CASE WHEN base.metadata_schema_id = -1 THEN '!UNKNOWN' ELSE scope.base_url END AS base_url,
    CASE WHEN base.metadata_schema_id = -1 THEN '1900-01-01'::timestamp ELSE scope.extract_datetime END AS extract_datetime,
    CASE WHEN base.metadata_schema_id = -1 THEN '1900-01-01'::timestamp ELSE scope.load_datetime END AS load_datetime
  FROM base
  CROSS JOIN scope
)

SELECT *
FROM final
