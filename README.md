# ImmortalWrt J4125 x86_64 (UEFI) 定制固件与 45 天定时编译

专为 **Intel J4125 / 4口 2.5G (`igc`) / UEFI** 软路由定制的 **ImmortalWrt `openwrt-24.10`** 自动化云端编译仓库，完整集成 **iStore 软件商店** 与全套常用插件，每 **45 天** 自动编译并发布至 GitHub Releases。

## 硬件与固件参数

| 参数 | 配置 |
| :--- | :--- |
| **目标平台** | `x86/64` (UEFI + Legacy 双镜像，推荐刷 `*-squashfs-combined-efi.img.gz`) |
| **源码分支** | `ImmortalWrt openwrt-24.10` (`opkg` 包管理，iStore 100% 兼容) |
| **默认管理 IP** | `192.168.50.189`（账户 `root`，首次全新刷机无密码） |
| **分区规划** | Boot `128MB` / RootFS `2048MB` (`squashfs` + `f2fs` overlay) |
| **定时周期** | **精准每 45 天自动编译一次**（每日 03:00 轻量门控检查上次 Release 时间） |

## 项目结构

```text
openwrt-imt/
├── .github/workflows/build-immortalwrt.yml  # 45天门控 + GitHub Actions 自动编译发布
├── config/x86_64.config                     # J4125 硬件驱动 + 全量插件 + iStore 配置
├── scripts/diy-part1.sh                     # 注入 iStore 及第三方 Feeds / 插件源码
├── scripts/diy-part2.sh                     # TurboACC、冲突清理、默认 IP 192.168.50.189
└── .gitattributes                           # 强制脚本使用 LF 换行符，防止 Windows CRLF 报错
```

## 内置核心插件

- **应用商店（新增）**：`iStore` (`luci-app-store`)
- **代理与分流**：`OpenClash`、`PassWall` (Xray / Sing-box / ChinaDNS-NG)、`Nikki` (Mihomo)
- **DNS 与广告过滤**：`AdGuardHome`、`MosDNS v5`、`SmartDNS`
- **网络加速与流控**：`TurboACC` (Flow Offload + Fullcone NAT + BBR)、`MWAN3`、`SyncDial`、`SQM`、`UPnP`、`OpenAppFilter (OAF)`、`Bandix`、`WireGuard`
- **内网穿透与远程**：`Lucky`、`DDNSTO`、`易有云 LinkEase`、`ZeroTier`
- **NAS / 容器 / 下载**：`Docker` + `Dockerman` + `docker-compose`、`DiskMan`、`PartExp 分区扩容`、`HD-Idle`、`KSMBD`、`FileBrowser-Go`、`qBittorrent`
- **系统工具与主题**：`TTYD`、`RamFree`、`PowerOff`、`Bootstrap` / `Material` / `Material3` / `Glass` / `Alpha`

## 快速启用步骤

1. 在 GitHub 上创建一个新的仓库（建议设为公开或私有均可，例如 `openwrt-imt`）。
2. 在本地 `d:\00.project\openwrt-imt` 目录执行推送：
   ```bash
   git init
   git add .
   git commit -m "feat: init J4125 ImmortalWrt 24.10 + iStore 45-day build pipeline"
   git branch -M main
   git remote add origin https://github.com/<你的用户名>/openwrt-imt.git
   git push -u origin main
   ```
3. 打开 GitHub 仓库的 **Settings → Actions → General → Workflow permissions**，确认勾选 **Read and write permissions**（用于自动发布 Release）。
4. 进入 **Actions → Build ImmortalWrt x86_64 (J4125 + iStore)**，点击 **Run workflow** 即可立即触发首次编译（通常耗时约 1.5 ~ 2.5 小时）；之后将自动每 **45 天** 编译发布一次。

## 刷机与升级注意事项

- **首次切换（从现有 SNAPSHOT `apk` 切到 `24.10 opkg`）**：建议先在 LuCI 备份配置文件（并单独导出 OpenClash/PassWall/MosDNS/Docker 等自定义规则），刷入 `*-generic-squashfs-combined-efi.img.gz` 时**取消勾选“保留配置”**，避免跨大版本配置冲突。
- **后续 45 天例行升级**：同属 `openwrt-24.10` 分支，可直接在 LuCI **系统 → 备份与升级** 中上传新的 `*-combined-efi.img.gz` 并**勾选“保留配置”**无损升级。
