{# 所在地から geocoder で求めた緯度経度を足す。所在地を「;」でつないだ行は最初の 1 つの位置 #}
{% macro tsukuba_geocoded(model) -%}
SELECT f.*, g.latitude, g.longitude, g.coordinates_level AS geocoding_level
FROM {{ ref(model) }} AS f
LEFT JOIN {{ ref('stg_tsukuba_geocode') }} AS g ON g.address = split_part(f.full_address, ';', 1)
{%- endmacro %}

{# 標準形式の緯度・経度。市区町村の代表点にしかならなかった行は位置が分からないので空欄 #}
{% macro tsukuba_ods_coordinate(column) -%}
CASE WHEN geocoding_level <> 'city' THEN {{ column }} END
{%- endmacro %}
