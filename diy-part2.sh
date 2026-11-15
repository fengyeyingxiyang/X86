#!/bin/bash
# 在 openwrt 源码目录内执行：固定 LAN 地址为 192.168.11.1
set -e

CFG=package/base-files/files/bin/config_generate
sed -i 's/192\.168\.1\.1/192.168.11.1/g' "$CFG"
grep -n '192.168.11.1' "$CFG"

# 保证 files 里的初始化脚本可执行
if [ -d files/etc/uci-defaults ]; then
  chmod +x files/etc/uci-defaults/* || true
fi
if [ -d files/usr/bin ]; then
  chmod +x files/usr/bin/* || true
fi
if [ -d files/etc/init.d ]; then
  chmod +x files/etc/init.d/* || true
fi
