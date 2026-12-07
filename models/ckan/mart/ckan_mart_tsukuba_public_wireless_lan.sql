{{ config(alias='mart_tsukuba_public_wireless_lan') }}
SELECT * FROM {{ ref('ckan_stg_tsukuba_public_wireless_lan') }}
