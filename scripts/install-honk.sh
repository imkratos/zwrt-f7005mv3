#!/usr/bin/env bash
set -euo pipefail

root=$1
apk=$2
. "$root/etc/openwrt_release"
# 两个定制固件的快照版本没有对应的独立软件源。
case "$DISTRIB_RELEASE" in
  SNAPSHOT|25.12-SNAPSHOT) series=25.12 ;;
  *) series=$(echo "$DISTRIB_RELEASE" | cut -d. -f1-2) ;;
esac
repo="@daeuniverse https://openwrt.daeuniverse.org/$series/packages/$DISTRIB_ARCH/packages.adb"
mkdir -p "$root/etc/apk/keys" "$root/etc/apk/repositories.d"
wget -O "$root/etc/apk/keys/daeuniverse.pem" https://openwrt.daeuniverse.org/public-key.pem
echo "$repo" > "$root/etc/apk/repositories.d/daeuniverse.list"

# --no-cache 直接获取最新索引。由 OpenWrt 的 prepare_rootfs 统一执行安装后脚本。
"$apk" --root "$root" --arch "$DISTRIB_ARCH" --keys-dir "$root/etc/apk/keys" \
  --repositories-file /dev/null --repository "$repo" --no-cache --no-scripts \
  add honk@daeuniverse luci-app-honk@daeuniverse luci-i18n-daeuniverse-zh-cn@daeuniverse
