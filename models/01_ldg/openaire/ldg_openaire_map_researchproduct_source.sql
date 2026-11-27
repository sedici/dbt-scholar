-- ¿Qué sources asociados a researchproduct entrega cada fila del lote de OpenAIRE?
with source as (
    select * from {{ source('openaire', 'map_researchproduct_source') }}
),
-- ¿Cómo renombra y tipa landing los sources de researchproduct?
renamed as (
    select 
        id::text as researchproduct_id,
        sources::text,
        _load_datetime::timestamp
    from source
),
-- ¿Cómo representa el ghost record un source desconocido de researchproduct?
ghost_record as (
    select
        '!UNKNOWN'::text as researchproduct_id,
        '!UNKNOWN'::text as sources,
        {{ ghost_record_load_datetime() }} as _load_datetime
),
-- ¿Qué relaciones entre researchproduct y source se cargan en el esquema ldg_openaire?
final as (
    select
        researchproduct_id,
        sources,
        _load_datetime
    from renamed

    union all

    select
        researchproduct_id,
        sources,
        _load_datetime
    from ghost_record
)

SELECT *
FROM final
