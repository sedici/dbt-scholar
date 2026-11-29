-- ¿Qué registros de metadata field entrega el lote de DSpace 5?
WITH source AS (
  SELECT * FROM {{ source('dspacedb5', 'metadatafieldregistry') }}
),
-- ¿Qué contexto de procedencia, institución, extracción y carga corresponde al lote?
scope AS (
  SELECT source_label, institution_ror, base_url, extract_datetime, load_datetime
  FROM {{ ref('ldg_dspacedb5__scope') }}
),
-- ¿Cómo renombra y tipa landing los atributos de metadata field?
renamed AS (
  SELECT
    metadata_field_id::bigint AS metadata_field_id,
    metadata_schema_id::bigint AS metadata_schema_id,
    element::text AS element,
    qualifier::text AS qualifier,
    scope_note::text AS scope_note
  FROM source
),
-- ¿Cómo representa el ghost record un metadata field desconocido?
ghost_record AS (
  SELECT
    -1::bigint AS metadata_field_id,
    -1::bigint AS metadata_schema_id,
    '!UNKNOWN'::text AS element,
    '!UNKNOWN'::text AS qualifier,
    '!UNKNOWN'::text AS scope_note
),
-- ¿Qué registros reúnen los metadata fields del lote y el ghost record?
base AS (
  SELECT
    renamed.*
  FROM renamed
  UNION ALL
  SELECT
    ghost_record.*
  FROM ghost_record
),
-- ¿Qué registros de metadata field y su contexto de carga se cargan en el esquema ldg_dspacedb5?
final AS (
  SELECT
    base.metadata_field_id,
    base.metadata_schema_id,
    base.element,
    base.qualifier,
    base.scope_note,
    CASE WHEN base.metadata_field_id = -1 THEN '!UNKNOWN' ELSE scope.source_label END AS source_label,
    CASE WHEN base.metadata_field_id = -1 THEN '!UNKNOWN' ELSE scope.institution_ror END AS institution_ror,
    CASE WHEN base.metadata_field_id = -1 THEN '!UNKNOWN' ELSE scope.base_url END AS base_url,
    CASE WHEN base.metadata_field_id = -1 THEN '1900-01-01'::timestamp ELSE scope.extract_datetime END AS extract_datetime,
    CASE WHEN base.metadata_field_id = -1 THEN '1900-01-01'::timestamp ELSE scope.load_datetime END AS load_datetime
  FROM base
  CROSS JOIN scope
)

SELECT *
FROM final
