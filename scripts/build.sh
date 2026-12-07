#!/usr/bin/env bash
# 市の HP から取ったファイルは data/assets に置く（pipelines/source_file.py）。fdl push がリポジトリに無いものを assets/<sha256> に上げる
mkdir -p data/assets
export FDL_ASSETS="${FDL_ASSETS:-$PWD/data/assets}"
exec "$(dirname "$0")/../shared/scripts/build-fdl.sh" "$@"
