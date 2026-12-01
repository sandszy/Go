#!/bin/sh
# Xcode Cloud 在克隆之后、构建之前跑这个脚本。
# 仓库里不带 KataGo 模型（.gitignore 排除了 *.bin.gz），云端要先下载，
# 不然打出来的包没有模型，不能打分、AI 也不能替对手应。
set -eu
cd "${CI_WORKSPACE:-$(dirname "$0")/..}"
Scripts/fetch-katago-model.sh
