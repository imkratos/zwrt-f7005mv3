# ZWRT F7005MV3 自动编译

使用 GitHub Actions 为 ZTE ZXHN F7005MV3（`zte/zx279133`）编译固件。两版使用同一个 [ZWRT `next`](https://github.com/fxfall/ZWRT/tree/next) 提交。

| 版本 | 集成内容 | 固件文件 |
| --- | --- | --- |
| `minimal` 精简版 | F7005MV3 上游基础配置，保留光口和板级驱动 | `*-minimal-squashfs-sysupgrade.bin`、`*-minimal-initramfs.itb` |
| `honk` 插件版 | 额外集成 `honk`、`luci-app-honk` 和运行依赖，内核内置 BTF | `*-honk-squashfs-sysupgrade.bin` |

初次使用时可在 LuCI 的「服务 → Honk」配置并启动。

## 构建与下载

- 每天北京时间 02:00 检查上游更新。推送编译配置或工作流也会触发构建。
- 在 [Actions](https://github.com/imkratos/zwrt-f7005mv3/actions/workflows/build.yml) 选 **Run workflow** 可立即检查。相同 ZWRT 提交与构建仓库提交已有发布时会跳过。
- 两版都通过镜像校验后，工作流把固件、软件包清单和 `SHA256SUMS` 发布到 [Releases](https://github.com/imkratos/zwrt-f7005mv3/releases)。各版固件也会保存在对应的 Actions 构建产物中。

使用固件前请核对设备型号和 SHA256。升级与内存引导操作见 [ZWRT 的 F7005MV3 文档](https://github.com/fxfall/ZWRT/blob/next/docs/ttl-flash-f7005mv3.md)。

构建流程参考 [NARIO520/zwrt-f7005mv3](https://github.com/NARIO520/zwrt-f7005mv3)。

仅插件版在打包时从 [daeuniverse 官方 APK 源](https://openwrt.daeuniverse.org/zh-cn/) 安装 `honk`、`luci-app-honk` 和 `luci-i18n-daeuniverse-zh-cn`，保留公钥和带标签的软件源。快照版使用 25.12 源，实际安装版本见固件清单。
