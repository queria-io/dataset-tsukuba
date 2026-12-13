#!/usr/bin/env bash
# 説明 (<model>.tabledoc.yml) の無いテーブルは Queria の一覧と検索に出さない。seed の tsukuba_emergency_shelter_20241201 が当たる
export FDL_UNDESCRIBED="${FDL_UNDESCRIBED:-hidden}"
# 市の HP から取ったファイルは data/assets に置く（pipelines/source_file.py）。fdl push がリポジトリに無いものを assets/<sha256> に上げる
mkdir -p data/assets
export FDL_ASSETS="${FDL_ASSETS:-$PWD/data/assets}"
exec "$(dirname "$0")/../shared/scripts/build-fdl.sh" "$@"
