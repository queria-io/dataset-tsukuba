"""施設の所在地ごとの geocoder の結果（pipelines/geocode.py）。緯度経度は市の一覧の値ではなく、所在地から求めた加工の結果"""

from pipelines import geocode


def model(dbt, session):
    # 所在地に緯度経度が無い一覧。dbt.ref はリテラルしか受けないので 1 つずつ書く
    tables = [
        dbt.ref("stg_tsukuba_care_service"),
        dbt.ref("stg_tsukuba_parking"),
        dbt.ref("stg_tsukuba_bicycle_parking"),
        dbt.ref("stg_tsukuba_educational_institution"),
        dbt.ref("stg_tsukuba_polling_place"),
        dbt.ref("stg_tsukuba_public_wireless_lan"),
    ]
    # 駐輪場は所在地を「;」でつないでいるので、最初の 1 つを引く
    addresses = {
        a
        for t in tables
        for (a,) in t.filter("full_address IS NOT NULL")
        .project("split_part(full_address, ';', 1)")
        .fetchall()
    }
    return geocode.geocode(sorted(addresses))
