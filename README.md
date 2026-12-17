# ZWRT 固件 · ZTE ZXHN F7005MV3

[下载最新固件](https://github.com/imkratos/zwrt-f7005mv3/releases/latest) · [查看构建状态](https://github.com/imkratos/zwrt-f7005mv3/actions/workflows/build.yml) · [升级与内存引导指南](https://github.com/fxfall/ZWRT/blob/next/docs/ttl-flash-f7005mv3.md)

本项目仅为 **ZTE ZXHN F7005MV3**（`zte/zx279133`）构建固件。每次发布的精简版和 Honk 版都基于同一个 [ZWRT `next`](https://github.com/fxfall/ZWRT/tree/next) 提交。

## 选择固件

| 用途 | 下载文件 |
| --- | --- |
| 升级到精简版，保留光口和板级驱动 | `zwrt-f7005mv3-minimal-squashfs-sysupgrade.bin` |
| 升级到 Honk 版，内置 Honk、LuCI 中文管理界面和内核 BTF | `zwrt-f7005mv3-honk-squashfs-sysupgrade.bin` |
| 按上游指南从内存引导精简版 | `zwrt-f7005mv3-minimal-initramfs.itb` |

使用前请核对设备型号，并用同一发布页的 `SHA256SUMS` 校验下载文件。每版的 `.manifest` 列出了实际打包的软件及版本。首次使用 Honk 时，在 LuCI 的 **服务 → Honk** 中配置并启动。

## Honk 版本与源码编译

工作流从 [Honk 版本标签](https://github.com/daeuniverse/honk/tags)中选取版本号最高的正式版、RC 或 beta，排除 debug。主版本号、次版本号和修订号相同时，优先级为 **正式版 > RC > beta**。每次构建锁定标签对应的提交，发布说明中可查看 Honk 和 ZWRT 的源码链接。

ZWRT 使用[固定版本的 OpenWrt 包定义](https://github.com/daeuniverse/openwrt-packages/tree/2feceaca37f9f54754a95a574a86220f508854ac)编译 Honk 核心、eBPF 程序、LuCI 管理界面和中文翻译。内嵌的 Doona 面板使用 Honk 指定并校验 SHA256 的前端资源。打包时无需从第三方 APK 源安装 Honk，固件也不会预置该源及其公钥。

## 自动构建与发布

- 每天北京时间 **02:00** 检查更新。即使 ZWRT 没有变化，Honk 发布新版本也会触发构建。
- 向 `main` 推送[构建配置](config/)、[脚本](scripts/)或[工作流](.github/workflows/build.yml)的改动会触发检查。也可以在 [Actions](https://github.com/imkratos/zwrt-f7005mv3/actions/workflows/build.yml) 中选择 **Run workflow** 手动检查。
- 如果 ZWRT 提交、本仓库提交、Honk 标签及其对应提交与最新发布完全一致，工作流会跳过构建。
- 两版都通过检查后，工作流更新[最新 Release](https://github.com/imkratos/zwrt-f7005mv3/releases/latest) 的固件、软件包清单和校验文件。只复用一个 `latest` 标签，指向本次构建使用的仓库提交。发布成功后清理旧的 `f7005mv3-*` Release 和对应标签。

构建流程参考 [NARIO520/zwrt-f7005mv3](https://github.com/NARIO520/zwrt-f7005mv3)。
