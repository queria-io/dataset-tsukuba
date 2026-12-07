{{ config(alias='mart_tsukuba_polling_place') }}
SELECT * FROM {{ ref('ckan_stg_tsukuba_polling_place') }}
