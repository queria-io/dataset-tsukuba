{{ config(alias='mart_tsukuba_population') }}
SELECT
    *,
    lg_code AS local_government_code
FROM {{ ref('ckan_stg_tsukuba_population') }}
