# つくば市オープンデータ

このデータセットは [queria-io/dataset-municipalities](https://github.com/queria-io/dataset-municipalities) の `cities/tsukuba` で作っています。このリポジトリは更新しません。

つくば市が公開しているオープンデータを、SQL で集計・地図表示できるテーブルにしたデータセットです。地区別・性別・年齢階級別の人口と、指定緊急避難場所・公衆無線LAN・消防水利・投票所・介護保険事業所・子育て施設・市立学校・駐輪場・駅前広場駐車場・オープンデータの一覧を収録しています。

施設の一覧は、英語の列名を持つ `city.*` と、デジタル庁「自治体標準オープンデータセット」の定義書どおりの日本語の列名・並びで並べた `ods.*` の 2 つの形で持ちます。SQL で使うときは `city`、標準形式のファイルとしてダウンロードするときは `ods` を使ってください。

## 使い方

最新の時点の地区別人口:

```sql
SELECT area_name, sum(population) AS population
FROM tsukuba.city.population_by_small_area
WHERE reference_date = (SELECT max(reference_date) FROM tsukuba.city.population_by_small_area)
GROUP BY area_name
ORDER BY population DESC;
```

## 出典と利用条件

[つくば市](https://www.city.tsukuba.lg.jp/)が公開しているオープンデータを整備して提供しています。

人口統計と自治体標準オープンデータセットの各一覧は、[市の HP のオープンデータ](https://www.city.tsukuba.lg.jp/opendata/10060.html)の各ページから、ビルドのたびに取り直します。ファイル名は更新のたびに変わるので、ページを読んでそのときのリンクを拾います。人口統計は全時点を取ります。上流に新しい時点が増えれば次のビルドで自動的に入るので、モデルを足す作業は要りません。

[つくば市オープンデータカタログ](https://t1070170.dupf.jp/ckan/)（CKAN）は年 1 回ほどしか更新されないので、CKAN から取った同じ表は `ckan`（英語の列名）と `ckan_ods`（定義書どおりの列名）にアーカイブとして置いています。新しい時点は `city` と `ods` を使ってください。

取得したファイルは `city.source_files` に 1 ファイル 1 行で並べ（URL・掲載ページ・SHA-256・ETag・Last-Modified・取得日時）、過去に取得したファイルの行も消さずに残します。`city` の各表の行は元のファイルを `source_sha256` で指します。`source_files` だけは毎回作り直さず、新しく取得したファイルの行を足す差分更新です（市が前のファイルを消すため、過去の一覧は取り直せません）。市の HP は更新のたびにファイルを差し替えて前のファイルを消すので、取得したファイルそのものも `https://data.queria.io/datasets/queria/tsukuba/assets/<sha256>` に残しています。

オープンデータ一覧の全ページと、そこに置かれた全ファイル（PDF・画像も含む）も、ビルドのたびに辿って取得します。一覧の行と掲載ページが開けたかは `city.open_data_pages`、ページとファイルの組は `city.open_data_files` にあり、取得したファイルは `source_files` と同じく保管しています。

上流は CP932 と UTF-8 が混在しています。読み手が単一の encoding を指定できるよう、取得の時点で UTF-8 に揃えています。

ライセンス: [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)

## テーブル: city.population_by_small_area

つくば市内の地区別・性別・年齢階級別の人口データです。2003年4月以降、4月・5月・10月を中心に年2〜3回の時点を収録しています。

すべての時点に同じ地区が揃っているわけではありません。新しい住宅地は途中から現れ、古い地区は途中で消えることがあります。地区を跨いで比べるときは同じ `reference_date` で揃えてください。

- local_government_code: 全国地方公共団体コード
- area_code / area_name: 地域コード / 地域名
- reference_date: 調査年月日
- sex: 性別（male / female）
- age_group: 年齢階級（0-4, 5-9, ..., 85+）
- population: 人口

## テーブル: city.emergency_shelters

つくば市の指定緊急避難場所の一覧です。公式 CSV を自治体標準オープンデータセット（ODF）形式に整形し、Queria のジオコーダーで住所を照合し、町字 ID と緯度経度を補完しています。

- local_government_code: 全国地方公共団体コード
- shelter_id: 避難場所 ID
- name / full_address: 名称 / 所在地
- prefecture / city / town / city_block: 正規化後の住所要素
- latitude / longitude: 緯度・経度（地番または街区の代表点。番号を照合できない住所は町字の代表点）
- is_flood_shelter / is_landslide_shelter / is_storm_surge_shelter / is_earthquake_shelter / is_tsunami_shelter / is_large_fire_shelter / is_inland_flooding_shelter / is_volcanic_shelter: 災害種別の対応フラグ
- source_url: 出典ページ URL

### 取得元と件数

取得元は市の公式ページに置かれた CSV 1 本で、`sources` にページと CSV の両方を挙げています。

- CSV: https://www.city.tsukuba.lg.jp/material/files/group/4/202412hinannbasyo.csv
- 時点: 2024 年 12 月
- 件数: 11 件（No.1〜11）。CSV は 4 列で、ODF 形式の 39 列へ整形しています

`city.emergency_shelters` の行数は、この CSV の件数と一致します。件数を根拠に使うときは、
つくば市の指定避難所や、国土地理院の全国データ（`gsi`）に含まれる同名の施設と混ぜないでください。
指定の趣旨も収録項目も別で、件数は一致しません。

## テーブル: ods.emergency_shelters

つくば市の指定緊急避難場所を、デジタル庁「自治体標準オープンデータセット」の指定緊急避難場所一覧の定義書どおりの列名（日本語）・並び・書き方で並べたテーブルです。Queria から CSV や Excel でダウンロードすれば、そのまま標準形式のファイルとして使えます。

中身は `city.emergency_shelters` と同じ 11 件です。SQL や地図で使うときは、英語の列名を持つそちらが扱いやすいです。

## テーブル: city.public_wireless_lans / ods.public_wireless_lans

つくば市の公衆無線LANアクセスポイント一覧です（[市の HP](https://www.city.tsukuba.lg.jp/shisei/sns/1006152.html)）。1行が設置場所と SSID の組で、同じ施設に SSID が複数あれば施設は複数行に現れます。所在地から Queria の geocoder で求めた緯度経度を足しています（`geocoding_level` が `city` の行は所在地を照合できず市の代表点）。

- local_government_code: 全国地方公共団体コード
- facility_id: ID（市が付けた番号）
- name / name_kana / name_en: 名称 / カナ / 英語
- full_address / prefecture / city / building_name: 所在地 / 都道府県 / 市区町村 / 方書
- installer: 設置者
- phone_number / phone_extension: 電話番号 / 内線番号
- ssid / coverage_area: SSID / 提供エリア
- website_url / notes: URL / 備考

`ods.public_wireless_lans` は同じ行を、自治体標準オープンデータセットの定義書どおりの列名・並び（28列）で並べたテーブルです。

## テーブル: city.fire_hydrants / ods.fire_hydrants

つくば市の消防水利の一覧です（[市の HP](https://www.city.tsukuba.lg.jp/1005656/1017656.html)）。防火水槽と消火栓の CSV 2本を1つの表にまとめ、種別で分けています。住所はありません。

- local_government_code: 全国地方公共団体コード
- facility_id: ID（支援系水利番号）
- facility_type: 種別（消火栓 / 防火水槽）
- latitude / longitude: 緯度 / 経度（日本の範囲に入らない値は NULL）
- diameter: 口径（消火栓の管径、ミリメートル）
- capacity: 容量（防火水槽のみ。単位は元データに書かれていない）
- fire_station / ownership: 管轄署所 / 公私別区分

`ods.fire_hydrants` は同じ行を、定義書どおりの列名・並び（16列）で並べたテーブルです。容量・管轄署所・公私別区分は定義書に列が無いので含みません。

## テーブル: city.polling_places / ods.polling_places

つくば市の投票所一覧です（[市の HP](https://www.city.tsukuba.lg.jp/shisei/senkyo/1002455.html)）。地区別に分かれたシートを1つの表にまとめています。期日前投票所は元データにありません。所在地から Queria の geocoder で求めた緯度経度を足しています（`geocoding_level` が `city` の行は所在地を照合できず市の代表点）。

- local_government_code: 全国地方公共団体コード
- voting_district_number: 投票区番号
- name / full_address: 名称 / 所在地（「茨城県つくば市」を前に付けている）
- prefecture / city: 都道府県 / 市区町村
- polling_place_type: 投票所区分（投票所）
- voting_district: 投票区名
- target_areas: 対象地区
- region: 地区（元のシート名）

`ods.polling_places` は同じ行を、自治体標準オープンデータセットのデータ項目定義書 C「投票所一覧」の列名・並び（31列）で並べたテーブルです。ID には投票区番号を使います。対象地区は定義書に列が無いので含みません。

## テーブル: city.care_services / ods.care_services

つくば市の介護保険事業所一覧です（[市の HP](https://www.city.tsukuba.lg.jp/kenko_iryo_fukushi/hoken/kaigohoken/1001267.html)）。1行が事業所とサービスの組です。事業所名・サービス種類・所在地・電話番号・法人名・介護保険事業所番号・定員・指定年月日を持ちます。所在地から Queria の geocoder で求めた緯度経度を足しています（`geocoding_level` が `city` の行は所在地を照合できず市の代表点）。介護保険事業所番号は、元データで落ちている先頭の 0 を補って 10 桁にしています。

`ods.care_services` は同じ行を、定義書A「介護サービス事業所一覧」の列名・並び（36列）で並べたテーブルです。

## テーブル: city.preschools / ods.preschools

つくば市の子育て施設の一覧です。認可保育所等一覧（`1005842`）・私立幼稚園・認定こども園一覧（`1005665`）・市立学校の一覧の幼稚園のシート（`1012715`）・地域子育て支援拠点（`1001133`）を1つにまとめ、元の一覧（市の HP のページ ID）を `source_dataset` に持ちます。全施設に緯度経度があります。市立幼稚園の緯度経度は、所在地から Queria の geocoder で求めたものです。

- 私立幼稚園・認定こども園一覧の認定こども園は認可保育所等一覧と同じ施設なので、認可保育所等一覧の行だけを残しています
- 地域子育て支援拠点の一覧にある出張子育て広場は、施設ではないので含みません

`ods.preschools` は定義書A「子育て施設一覧」の列名・並び（53列）で並べたテーブルです。種別は定義書の選択肢に読み替えています。型が書かれていない認定こども園は種別を空欄にしています。

## テーブル: city.educational_institutions / ods.educational_institutions

つくば市立の小学校・中学校・義務教育学校・幼稚園の一覧です（[市の HP](https://www.city.tsukuba.lg.jp/1005656/1012715.html)）。学校種・所在地・電話番号・通学区域を持ちます。学校コードはありません。所在地から Queria の geocoder で求めた緯度経度を足しています（`geocoding_level` が `city` の行は所在地を照合できず市の代表点）。

`ods.educational_institutions` は定義書C「教育機関一覧」の列名・並び（23列）で並べたテーブルです。所在地は町字と番地以下に分けています。

## テーブル: city.bicycle_parkings / ods.bicycle_parkings

つくば市の自転車等駐車場の一覧です（[市の HP](https://www.city.tsukuba.lg.jp/kurashi/kotsu/jitensha/1001481.html)）。工区に分かれた駐輪場は1行にまとめています。最寄りの TX 駅・利用時間・定期と一時の料金と台数を持ちます。所在地から Queria の geocoder で求めた緯度経度を足しています（`geocoding_level` が `city` の行は所在地を照合できず市の代表点）。

`ods.bicycle_parkings` は定義書C「公営駐輪場一覧」の列名・並び（40列）で並べたテーブルです。料金と利用時間は料金備考・日時備考に文章のまま入れ、最大駐輪台数には全車種の台数の合計を入れています。

## テーブル: city.parkings / ods.parkings

つくば市の駅前広場駐車場（送迎用）の一覧です（[市の HP](https://www.city.tsukuba.lg.jp/kurashi/kotsu/1017010/1001469.html)）。所在地から Queria の geocoder で求めた緯度経度を足しています（`geocoding_level` が `city` の行は所在地を照合できず市の代表点）。

`ods.parkings` は定義書C「公営駐車場一覧」の列名・並び（43列）で並べたテーブルです。台数は車種ごとに分かれていないので、最大駐車台数の列は空欄です。

## テーブル: city.open_datasets / ods.open_datasets

つくば市のオープンデータ一覧です（[市の HP](https://www.city.tsukuba.lg.jp/opendata/1000081/1000082.html)）。データ名称・分類・掲載ページの URL・ライセンス・最終更新日を持ちます。

`ods.open_datasets` は定義書A「オープンデータ一覧」の列名・並び（45列）で並べたテーブルです。

## ライセンス

このリポジトリのコードのライセンスは [MIT](LICENSE.md) です。データには適用されません。データの利用条件は、出典の説明を確認してください。
