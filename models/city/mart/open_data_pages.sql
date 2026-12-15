{# 市の HP のオープンデータ一覧の 1 行を 1 行に。掲載ページが開けたかを http_status に持つ #}
SELECT
    row_no,
    category,
    title,
    license,
    release_date,
    page_url,
    http_status
FROM {{ ref('raw_tsukuba_catalog_page') }}
ORDER BY row_no
