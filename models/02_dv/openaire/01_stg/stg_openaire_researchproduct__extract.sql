{{ config(materialized='view') }}

-- ¿Qué eventos de extracción recibe staging desde landing?
WITH extraction AS (
    SELECT
        researchproduct_id,
        _filter_param,
        _filter_value,
        extract_datetime,
        load_datetime
    FROM {{ ref('ldg_openaire_researchproduct__extract') }}
),

-- ¿Qué claves identifican el researchproduct y su evento de extracción para Data Vault?
final AS (
    SELECT
        researchproduct_hk,
        researchproduct_id,
        _filter_param,
        _filter_value,
        load_datetime,
        extract_datetime,
        source,
        _filter_param_cdk,
        _filter_value_cdk,
        {{ automate_dv.hash(
            columns=['researchproduct_hk', 'extract_datetime', '_filter_param_cdk', '_filter_value_cdk'],
            alias='extract_cdk'
        ) }},
        {{ automate_dv.hash(
            columns=['_filter_param', '_filter_value', 'extract_datetime'],
            alias='researchproduct_extract_hashdiff',
            is_hashdiff=true
        ) }}
    FROM (
        SELECT
            {{ automate_dv.hash(columns='researchproduct_id', alias='researchproduct_hk') }},
            researchproduct_id,
            _filter_param,
            _filter_value,
            load_datetime,
            extract_datetime,
            '!OPENAIRE' AS source,
            COALESCE(_filter_param, '') AS _filter_param_cdk,
            COALESCE(_filter_value, '') AS _filter_value_cdk
        FROM extraction
    ) AS prepared
)

SELECT *
FROM final
