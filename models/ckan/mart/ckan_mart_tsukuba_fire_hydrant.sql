{{ config(alias='mart_tsukuba_fire_hydrant') }}
SELECT * FROM {{ ref('ckan_stg_tsukuba_fire_hydrant') }}
