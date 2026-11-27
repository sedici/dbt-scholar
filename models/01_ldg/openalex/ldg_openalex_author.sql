{{ config(materialized='table')}}

-- ¿Qué identificador y atributos de author entrega cada fila del lote de OpenAlex?
with source as (
    select 
        id as author_id,
        orcid,
        display_name,
        works_count,
        cited_by_count,
        updated_date,
        created_date,
        _load_datetime   
    from {{ source('openalex', 'author') }}
),

-- ¿Cómo tipa landing el identificador, los atributos y las fechas de author?
casted as (
    select
        author_id::text,
        orcid::text,
        display_name::text,
        works_count::text,
        cited_by_count::int,
        updated_date::timestamp,
        created_date::timestamp,
        _load_datetime::timestamp
    from source
),
-- ¿Cómo representa el ghost record un author desconocido?
ghost_record as (
    select
        '!UNKNOWN'::text as author_id,
        '!UNKNOWN'::text as orcid,
        '!UNKNOWN'::text as display_name,
        '!UNKNOWN'::text as works_count,
        -1::int as cited_by_count,
        '1900-01-01'::timestamp as updated_date,
        '1900-01-01'::timestamp as created_date,
        {{ ghost_record_load_datetime() }} as _load_datetime
),

-- ¿Qué registros de author se cargan en el esquema ldg_openalex?
final as (
    select
        author_id,
        orcid,
        display_name,
        works_count,
        cited_by_count,
        updated_date,
        created_date,
        _load_datetime
    from casted

    union all

    select
        author_id,
        orcid,
        display_name,
        works_count,
        cited_by_count,
        updated_date,
        created_date,
        _load_datetime
    from ghost_record
)

SELECT *
FROM final
