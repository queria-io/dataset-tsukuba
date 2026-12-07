SELECT
    * EXCLUDE (source_path),
    lg_code AS local_government_code,
    {{ tsukuba_source_sha256('source_path') }} AS source_sha256
FROM {{ ref('stg_tsukuba_population') }}
