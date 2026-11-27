-- ¿Qué filtro de extracción acompaña a cada researchproduct del lote de OpenAIRE?
with source as (
  select * from {{ source('openaire', 'researchproduct') }}
),
-- ¿Qué relaciones entre researchproduct y filtro de extracción se cargan en el esquema ldg_openaire?
final as (
  select
    id::text as researchproduct_id,
    _filter_param::text as _filter_param,
    _filter_value::text as _filter_value,
    _load_datetime::timestamp as _load_datetime
  from source
)

SELECT *
FROM final
