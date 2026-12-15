{# 掲載ページに置かれたファイルを 1 行に。ファイルの中身は source_files の sha256 で引く #}
SELECT
    f.page_url,
    f.file_url,
    f.link_text,
    lower(regexp_extract(f.file_url, '\.([A-Za-z0-9]+)$', 1)) AS file_format,
    f.sha256 AS source_sha256,
    f.error
FROM {{ ref('raw_tsukuba_catalog_file') }} f
ORDER BY f.page_url, f.file_url
