#!/bin/bash
# 用法：build-image.sh <imagebuilder 目录> <files 目录>
# 先带上全部包构建；官方源里不存在的“可选包”自动剔除后重试，必需包缺失则直接失败。
set -u
IB="$1"
FILES_DIR="$2"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"

read_list() { grep -v '^\s*#' "$1" | tr -s ' \t\n' ' '; }
REQ="$(read_list "$ROOT/packages-required.txt")"
OPT="$(read_list "$ROOT/packages-optional.txt")"
PKGS="$REQ $OPT"

cd "$IB" || exit 1
for attempt in $(seq 1 15); do
  echo "=== make image（第 $attempt 次）==="
  make image PROFILE="generic" PACKAGES="$PKGS" FILES="$FILES_DIR" \
    ROOTFS_PARTSIZE=1024 KERNEL_PARTSIZE=64 2>&1 | tee build.log
  [ "${PIPESTATUS[0]}" = 0 ] && exit 0

  missing="$(sed -nE 's/^[[:space:]]+([^[:space:]]+) \(no such package\).*/\1/p' build.log | sort -u)"
  if [ -z "$missing" ]; then
    echo "::error::构建失败，且不是“包不存在”类错误，请查看上面的日志"
    exit 1
  fi
  for p in $missing; do
    if echo " $REQ " | grep -q " $p "; then
      echo "::error::必需软件包在官方源中不存在: $p"
      exit 1
    fi
    echo "::warning::可选软件包在官方源中不存在，已跳过: $p"
    PKGS="$(echo " $PKGS " | sed "s/ $p / /g")"
  done
done
echo "::error::重试次数用完仍未成功"
exit 1
