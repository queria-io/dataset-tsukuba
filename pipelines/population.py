"""自治体標準オープンデータセット「地域・年齢別人口」を取得する。

市の HP の 1 ページ（HP_PAGE）に、平成15年度からの各時点が1ファイルずつ載っている。
どの時点かは CSV の `調査年月日` 列が持っているので、ファイル名からは読まない。
"""

from __future__ import annotations

import logging
from pathlib import Path

from pipelines.fetch import download
from pipelines.hp import page_resources

logger = logging.getLogger("pipelines.population")

HP_PAGE = "https://www.city.tsukuba.lg.jp/1005656/1005680.html"

# ページには「行政区別年齢別人口」など別系統のファイルも並ぶので、
# 自治体標準オープンデータセットの命名規則でふるいにかける
FILENAME_PREFIX = "082201_population_"

# 上流が一部しか返さなかったときに、黙って収録期間の短いテーブルを作り直して
# publish してしまうのを止める下限。**この数を下回ったら履歴が消える。**
# 2026-12 時点で HP に72件あり、上流は時点を減らさないので、下回るのは
# ページの構成が変わったとき。そのときは人が見て決める
MIN_EXPECTED_FILES = 60


def download_population(dest: str) -> list[Path]:
    found = page_resources(HP_PAGE, "CSV")
    resources = [r for r in found if r.name.startswith(FILENAME_PREFIX)]
    # 上流は CP932 と UTF-8 が混在している。読み手が1つの encoding を指定できるよう揃える
    paths = download(resources, Path(dest), normalize_encoding=True)

    if len(paths) < MIN_EXPECTED_FILES:
        raise SystemExit(
            f"population: {len(paths)} ファイルしか取れなかった (下限 {MIN_EXPECTED_FILES})。"
            " 上流のページの構成が変わった可能性がある。"
            " このまま進めると収録期間の短いテーブルで既存の履歴を置き換えてしまう"
        )

    logger.info("population: %d ファイル", len(paths))
    return paths
