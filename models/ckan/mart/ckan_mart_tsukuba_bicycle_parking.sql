{{ config(alias='mart_tsukuba_bicycle_parking') }}
SELECT * FROM {{ ref('ckan_stg_tsukuba_bicycle_parking') }}
