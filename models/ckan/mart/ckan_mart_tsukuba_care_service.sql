{{ config(alias='mart_tsukuba_care_service') }}
SELECT * FROM {{ ref('ckan_stg_tsukuba_care_service') }}
