{{ config(alias='mart_tsukuba_preschool') }}
SELECT * FROM {{ ref('ckan_stg_tsukuba_preschool') }}
