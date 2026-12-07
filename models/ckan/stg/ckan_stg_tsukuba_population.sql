{{ config(alias='stg_tsukuba_population') }}
{{ transform_population(ref('ckan_raw_tsukuba_population')) }}
