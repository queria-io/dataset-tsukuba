{{ config(alias='mart_tsukuba_open_data_list') }}
SELECT * FROM {{ ref('ckan_stg_tsukuba_open_data_list') }}
