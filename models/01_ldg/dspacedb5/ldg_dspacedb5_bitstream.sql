-- ¿Qué registros de bitstream entrega el lote de DSpace 5?
WITH source AS (
  SELECT * FROM {{ source('dspacedb5', 'bitstream') }}
),
-- ¿Qué contexto de procedencia, institución, extracción y carga corresponde al lote?
scope AS (
  SELECT source_label, institution_ror, base_url, extract_datetime, load_datetime
  FROM {{ ref('ldg_dspacedb5__scope') }}
),
-- ¿Cómo renombra y tipa landing los atributos de bitstream?
renamed AS (
  SELECT
    bitstream_id::bigint AS bitstream_id,
    bitstream_format_id::bigint AS bitstream_format_id,
    size_bytes::bigint AS size_bytes,
    checksum::text AS checksum,
    checksum_algorithm::text AS checksum_algorithm,
    internal_id::text AS internal_id,
    deleted::boolean AS deleted,
    store_number::integer AS store_number,
    sequence_id::bigint AS sequence_id
  FROM source
),
-- ¿Cómo representa el ghost record un bitstream desconocido?
ghost_record AS (
  SELECT
    -1::bigint AS bitstream_id,
    -1::bigint AS bitstream_format_id,
    -1::bigint AS size_bytes,
    '!UNKNOWN'::text AS checksum,
    '!UNKNOWN'::text AS checksum_algorithm,
    '!UNKNOWN'::text AS internal_id,
    false::boolean AS deleted,
    -1::integer AS store_number,
    -1::bigint AS sequence_id
),
-- ¿Qué registros reúnen los bitstreams del lote y el ghost record?
base AS (
  SELECT
    renamed.*
  FROM renamed
  UNION ALL
  SELECT
    ghost_record.*
  FROM ghost_record
),
-- ¿Qué registros de bitstream y su contexto de carga se cargan en el esquema ldg_dspacedb5?
final AS (
  SELECT
    base.bitstream_id,
    base.bitstream_format_id,
    base.size_bytes,
    base.checksum,
    base.checksum_algorithm,
    base.internal_id,
    base.deleted,
    base.store_number,
    base.sequence_id,
    CASE WHEN base.bitstream_id = -1 THEN '!UNKNOWN' ELSE scope.source_label END AS source_label,
    CASE WHEN base.bitstream_id = -1 THEN '!UNKNOWN' ELSE scope.institution_ror END AS institution_ror,
    CASE WHEN base.bitstream_id = -1 THEN '!UNKNOWN' ELSE scope.base_url END AS base_url,
    CASE WHEN base.bitstream_id = -1 THEN '1900-01-01'::timestamp ELSE scope.extract_datetime END AS extract_datetime,
    CASE WHEN base.bitstream_id = -1 THEN '1900-01-01'::timestamp ELSE scope.load_datetime END AS load_datetime
  FROM base
  CROSS JOIN scope
)

SELECT *
FROM final
