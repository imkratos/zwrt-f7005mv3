#!/usr/bin/env bash
set -euo pipefail

variant=$1
project=$(cd "$(dirname "$0")/.." && pwd)
device=zte_f7005mv3
base_config="$project/config/f7005mv3.config"
cp "$base_config" .config

case "$variant" in
  minimal)
    echo 'CONFIG_TARGET_ROOTFS_INITRAMFS=y' >> .config
    ;;
  honk)
    cp "$project/scripts/install-honk.sh" .
    perl -i -pe 'print "\t\$(FAKEROOT) bash \$(TOPDIR)/install-honk.sh \$(TARGET_DIR) \$(STAGING_DIR_HOST)/bin/apk\n" if /^\s*\$\(CP\) \$\(TARGET_DIR\) \$\(TARGET_DIR_ORIG\)$/' package/Makefile
    cat "$project/config/honk.config" >> .config
    ;;
  *)
    echo "未知固件版本 $variant" >&2
    exit 1
    ;;
esac

cp .config "$RUNNER_TEMP/$variant.config"
./scripts/feeds update -a
./scripts/feeds install -a
cp "$RUNNER_TEMP/$variant.config" .config
make defconfig

while IFS= read -r setting; do
  if ! grep -Fx "$setting" .config; then
    echo "::error::构建配置缺少 $setting"
    exit 1
  fi
done < <(grep '^CONFIG_.*=y$' "$RUNNER_TEMP/$variant.config")

make -j"$(nproc)" download
make -j"$(nproc)" V=s 2>&1 | tee build.log

shopt -s failglob
target=bin/targets/zte/zx279133
manifest=("$target"/*-"$device".manifest)
upgrade=("$target"/*-"$device"-squashfs-sysupgrade.bin)
test -s "${manifest[@]}"
test -s "${upgrade[@]}"

# 以实际镜像的包清单为准，避免上游默认配置带入参考项目的附加插件。
while IFS= read -r package; do
  if grep -Eq "^$package[[:space:]]" "${manifest[0]}"; then
    echo "::error::镜像包含已排除的包 $package"
    exit 1
  fi
done < <(sed -n 's/^# CONFIG_PACKAGE_\(.*\) is not set$/\1/p' "$base_config")

out="$project/out"
prefix="zwrt-f7005mv3-$variant"
mkdir -p "$out"
if [[ "$variant" == honk ]]; then
  grep -E '^honk[[:space:]]+-[[:space:]]' "${manifest[0]}"
  grep -E '^luci-app-honk[[:space:]]+-[[:space:]]' "${manifest[0]}"
  grep -E '^luci-i18n-daeuniverse-zh-cn[[:space:]]+-[[:space:]]' "${manifest[0]}"
  kernel=(build_dir/target-*/linux-zte_zx279133/linux-*/vmlinux)
  readelf -SW "${kernel[@]}" | grep -E '[[:space:]]\.BTF[[:space:]]'
else
  if grep -Eq '^(honk|luci-app-honk)[[:space:]]' "${manifest[0]}"; then
    echo '::error::精简版镜像包含 Honk'
    exit 1
  fi
  initramfs=("$target"/*-"$device"-initramfs.itb)
  test -s "${initramfs[@]}"
  cp "${initramfs[@]}" "$out/$prefix-initramfs.itb"
fi

cp "${upgrade[@]}" "$out/$prefix-squashfs-sysupgrade.bin"
cp "${manifest[@]}" "$out/$prefix.manifest"
