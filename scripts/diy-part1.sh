#!/bin/bash
# ==============================================================================
# diy-part1.sh - 在 ./scripts/feeds update -a 之前执行
# 功能：注入 iStore 及现有固件全部第三方软件源与插件仓库
# ==============================================================================
set -euo pipefail

echo ">>> [DIY-1] 添加第三方 Feeds (iStore / NAS / PassWall / Nikki)..."

add_feed() {
    local name="$1"
    local url="$2"
    if ! grep -q "^src-git ${name} " feeds.conf.default; then
        echo "src-git ${name} ${url}" >> feeds.conf.default
        echo "    + Added feed: ${name} -> ${url}"
    fi
}

# iStore 软件商店及易有云 / DDNSTO 生态
add_feed "istore"            "https://github.com/linkease/istore;main"
add_feed "nas"               "https://github.com/linkease/nas-packages;master"
add_feed "nas_luci"          "https://github.com/linkease/nas-packages-luci;main"

# 科学上网生态（PassWall / Nikki）
add_feed "passwall_packages" "https://github.com/Openwrt-Passwall/openwrt-passwall-packages;main"
add_feed "passwall_luci"     "https://github.com/Openwrt-Passwall/openwrt-passwall;main"
add_feed "nikki"             "https://github.com/nikkinikki-org/OpenWrt-nikki;main"

echo ">>> [DIY-1] 拉取独立第三方插件到 package/custom..."
mkdir -p package/custom

clone_pkg() {
    local repo="$1"
    local dir="$2"
    local branch="${3:-}"
    rm -rf "package/custom/${dir}"
    if [ -n "${branch}" ]; then
        git clone --depth=1 -b "${branch}" "https://github.com/${repo}.git" "package/custom/${dir}"
    else
        git clone --depth=1 "https://github.com/${repo}.git" "package/custom/${dir}"
    fi
}

# 代理：OpenClash
clone_pkg "vernesong/OpenClash"              "openclash"               "master"

# DNS & 广告过滤：MosDNS v5 / AdGuardHome LuCI
clone_pkg "sbwml/luci-app-mosdns"            "luci-app-mosdns"         "v5"
clone_pkg "kongfl888/luci-app-adguardhome"   "luci-app-adguardhome"

# 内网穿透 / 工具：Lucky / OAF 应用过滤 / Bandix 流量监控 / PartExp / PowerOff
clone_pkg "gdy666/luci-app-lucky"            "luci-app-lucky"          "main"
clone_pkg "destan19/OpenAppFilter"           "OpenAppFilter"           "master"
clone_pkg "timsaya/openwrt-bandix"           "openwrt-bandix"
clone_pkg "timsaya/luci-app-bandix"          "luci-app-bandix"
clone_pkg "sirpdboy/luci-app-partexp"        "luci-app-partexp"
clone_pkg "sirpdboy/luci-app-poweroffdevice" "luci-app-poweroffdevice"

# 额外主题：Glass / Alpha / Material3
clone_pkg "rchen14b/luci-theme-glass"        "luci-theme-glass"
clone_pkg "derisamedia/luci-theme-alpha"     "luci-theme-alpha"
clone_pkg "KawaiiHachimi/luci-theme-material3" "luci-theme-material3"

echo ">>> [DIY-1] 完成！"
