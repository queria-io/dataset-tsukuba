{{ config(alias='mart_tsukuba_educational_institution') }}
SELECT * FROM {{ ref('ckan_stg_tsukuba_educational_institution') }}
