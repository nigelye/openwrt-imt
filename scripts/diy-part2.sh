#!/bin/bash
# ==============================================================================
# diy-part2.sh - 在 ./scripts/feeds update -a 之后、feeds install -a 之前/之后执行
# 功能：解决包冲突、注入 TurboACC、定制默认 LAN IP (192.168.50.189) 与系统参数
# ==============================================================================
set -euo pipefail

echo ">>> [DIY-2] 清理可能与第三方源码冲突的官方旧版包..."
# MosDNS v5 由 sbwml/luci-app-mosdns 提供
rm -rf feeds/packages/net/mosdns
rm -rf feeds/luci/applications/luci-app-mosdns
rm -rf feeds/packages/utils/v2dat

# PassWall 由 xiaorouji/openwrt-passwall 提供
rm -rf feeds/luci/applications/luci-app-passwall

# AdGuardHome LuCI 由 kongfl888/luci-app-adguardhome 提供（保留官方 adguardhome 核心）
rm -rf feeds/luci/applications/luci-app-adguardhome

# Lucky 由 gdy666/luci-app-lucky 提供
rm -rf feeds/packages/net/lucky
rm -rf feeds/luci/applications/luci-app-lucky

echo ">>> [DIY-2] 集成 TurboACC (Firewall4 + nft-fullcone + Flow Offload，无 SFE 内核补丁更稳定)..."
if curl -fsSL https://raw.githubusercontent.com/chenmozhijin/turboacc/luci/add_turboacc.sh -o add_turboacc.sh; then
    bash add_turboacc.sh --no_sfe
    rm -f add_turboacc.sh
else
    echo "WARNING: 下载 add_turboacc.sh 失败，将跳过 TurboACC 集成。"
fi

echo ">>> [DIY-2] 重新安装全部 Feeds（优先使用自定义 Feeds）..."
./scripts/feeds install -a -f -p istore
./scripts/feeds install -a -f -p nas
./scripts/feeds install -a -f -p nas_luci
./scripts/feeds install -a -f -p passwall_packages
./scripts/feeds install -a -f -p passwall_luci
./scripts/feeds install -a -f -p nikki
./scripts/feeds install -a

echo ">>> [DIY-2] 自定义默认网络与系统配置..."
# 1. 修改默认 LAN 管理 IP 为 192.168.50.189
sed -i 's/192\.168\.1\.1/192.168.50.189/g' package/base-files/files/bin/config_generate

# 2. 修改默认主机名
sed -i "s/hostname='ImmortalWrt'/hostname='ImmortalWrt-J4125'/g" package/base-files/files/bin/config_generate

# 3. 写入自定义编译日期标识
BUILD_DATE="$(date +%Y.%m.%d)"
if [ -f package/emortal/default-settings/files/99-default-settings ]; then
    sed -i "s/DISTRIB_DESCRIPTION='.*'/DISTRIB_DESCRIPTION='ImmortalWrt 24.10 J4125 (${BUILD_DATE}) '/g" \
        package/emortal/default-settings/files/99-default-settings || true
fi

# 4. 确保自定义脚本权限正确
chmod +x package/custom/openclash/luci-app-openclash/root/etc/init.d/openclash 2>/dev/null || true

echo ">>> [DIY-2] 完成！"
