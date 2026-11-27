{% set map_researchproduct_instance_relation = source('openaire', 'map_researchproduct_instance') %}
{% if execute %}
  {% set map_researchproduct_instance_col_names = adapter.get_columns_in_relation(map_researchproduct_instance_relation) | map(attribute='name') | map('lower') | list %}
{% else %}
  {% set map_researchproduct_instance_col_names = none %}
{% endif %}

-- ¿Qué instances asociadas a researchproduct entrega cada fila del lote de OpenAIRE?
with source as (
  select * from {{ map_researchproduct_instance_relation }}
),
-- ¿Cómo renombra y tipa landing los atributos de cada instance de researchproduct?
renamed as (
  select
    id::text as researchproduct_id,
    license::text,
    {{ safe_cast(map_researchproduct_instance_relation, 'publicationDate', 'text', alias='publication_date', col_names=map_researchproduct_instance_col_names, default_mode='ghost') }},
    refereed::text,
    type::text,
    urls::text as url,
    {{ safe_cast(map_researchproduct_instance_relation, 'accessRight.code', 'text', alias='accessright_code', col_names=map_researchproduct_instance_col_names, default_mode='ghost') }},
    {{ safe_cast(map_researchproduct_instance_relation, 'accessRight.label', 'text', alias='accessright_label', col_names=map_researchproduct_instance_col_names, default_mode='ghost') }},
    {{ safe_cast(map_researchproduct_instance_relation, 'accessRight.openAccessRoute', 'text', alias='accessright_openaccessroute', col_names=map_researchproduct_instance_col_names, default_mode='ghost') }},
    {{ safe_cast(map_researchproduct_instance_relation, 'accessRight.scheme', 'text', alias='accessright_scheme', col_names=map_researchproduct_instance_col_names, default_mode='ghost') }},
    {{ safe_cast(map_researchproduct_instance_relation, 'collectedFrom.key', 'text', alias='collectedfrom_key', col_names=map_researchproduct_instance_col_names, default_mode='ghost') }},
    {{ safe_cast(map_researchproduct_instance_relation, 'collectedFrom.value', 'text', alias='collectedfrom_value', col_names=map_researchproduct_instance_col_names, default_mode='ghost') }},
    {{ safe_cast(map_researchproduct_instance_relation, 'hostedBy.key', 'text', alias='hostedby_key', col_names=map_researchproduct_instance_col_names, default_mode='ghost') }},
    {{ safe_cast(map_researchproduct_instance_relation, 'hostedBy.value', 'text', alias='hostedby_value', col_names=map_researchproduct_instance_col_names, default_mode='ghost') }},
    {{ safe_cast(map_researchproduct_instance_relation, 'articleProcessingCharge.amount', 'text', alias='apc_amount', col_names=map_researchproduct_instance_col_names, default_mode='ghost') }},
    {{ safe_cast(map_researchproduct_instance_relation, 'articleProcessingCharge.currency', 'text', alias='apc_currency', col_names=map_researchproduct_instance_col_names, default_mode='ghost') }},
    scheme::text,
    value::text,
    _load_datetime::timestamp
  from source
),
-- ¿Cómo representa el ghost record una instance desconocida de researchproduct?
ghost_record as (
  select
    '!UNKNOWN'::text as researchproduct_id,
    '!UNKNOWN'::text as license,
    '!UNKNOWN'::text as publication_date,
    '!UNKNOWN'::text as refereed,
    '!UNKNOWN'::text as type,
    '!UNKNOWN'::text as url,
    '!UNKNOWN'::text as accessright_code,
    '!UNKNOWN'::text as accessright_label,
    '!UNKNOWN'::text as accessright_openaccessroute,
    '!UNKNOWN'::text as accessright_scheme,
    '!UNKNOWN'::text as collectedfrom_key,
    '!UNKNOWN'::text as collectedfrom_value,
    '!UNKNOWN'::text as hostedby_key,
    '!UNKNOWN'::text as hostedby_value,
    '!UNKNOWN'::text as apc_amount,
    '!UNKNOWN'::text as apc_currency,
    '!UNKNOWN'::text as scheme,
    '!UNKNOWN'::text as value,
    {{ ghost_record_load_datetime() }} as _load_datetime
),
-- ¿Qué instances de researchproduct y sus atributos se cargan en el esquema ldg_openaire?
final as (
  select
    researchproduct_id,
    license,
    publication_date,
    refereed,
    type,
    url,
    accessright_code,
    accessright_label,
    accessright_openaccessroute,
    accessright_scheme,
    collectedfrom_key,
    collectedfrom_value,
    hostedby_key,
    hostedby_value,
    apc_amount,
    apc_currency,
    scheme,
    value,
    _load_datetime
  from renamed

  union all

  select
    researchproduct_id,
    license,
    publication_date,
    refereed,
    type,
    url,
    accessright_code,
    accessright_label,
    accessright_openaccessroute,
    accessright_scheme,
    collectedfrom_key,
    collectedfrom_value,
    hostedby_key,
    hostedby_value,
    apc_amount,
    apc_currency,
    scheme,
    value,
    _load_datetime
  from ghost_record
)

SELECT *
FROM final
