{{ config(alias='mart_tsukuba_parking') }}
SELECT * FROM {{ ref('ckan_stg_tsukuba_parking') }}
