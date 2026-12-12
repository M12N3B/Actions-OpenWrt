#!/bin/bash
#
# https://github.com/P3TERX/Actions-OpenWrt
# File name: diy-part2.sh
# Description: OpenWrt DIY script part 2 (After Update feeds)
#
# Copyright (c) 2019-2024 P3TERX <https://p3terx.com>
#
# This is free software, licensed under the MIT License.
# See /LICENSE for more information.
#

# Modify default IP
sed -i 's/192.168.1.1/10.0.0.1/g' package/base-files/files/bin/config_generate

# Modify default theme
#sed -i 's/luci-theme-bootstrap/luci-theme-argon/g' feeds/luci/collections/luci/Makefile

# Modify hostname
#sed -i 's/OpenWrt/P3TERX-Router/g' package/base-files/files/bin/config_generate
# 使用 sed 命令注释掉 turboacc-mtk 相关的配置行
sed -i 's/^CONFIG_PACKAGE_luci-app-turboacc-mtk=y/# CONFIG_PACKAGE_luci-app-turboacc-mtk is not set/' .config
sed -i 's/^CONFIG_PACKAGE_luci-app-turboacc=y/# CONFIG_PACKAGE_luci-app-turboacc is not set/' .config

# --- 以下为小米 AX3000T 定制配置 ---

# 1. 使用源码自带的 MT7981 配置
cp defconfig/mt7981-ax3000.config .config

# 2. 裁剪设备（只保留初代 AX3000T，去掉其他机型）
# 注意：如果你的设备是新的 AN8855 版本，请把 xiaomi_mi-router-ax3000t 换成带 an8855 的名字
sed -i '/^CONFIG_TARGET_DEVICE_/ { /DEVICE_xiaomi_mi-router-ax3000t=y/! d }' .config

# 3. 强制开启闭源无线驱动 (mt_wifi) 和 硬件加速 (HNAT)
echo "CONFIG_PACKAGE_kmod-mt_wifi=y" >> .config
echo "CONFIG_PACKAGE_kmod-mediatek_hnat=y" >> .config

# 4. 强制禁用开源 mt76 驱动（防止冲突导致编译失败）
echo "# CONFIG_PACKAGE_kmod-mt76 is not set" >> .config
echo "# CONFIG_PACKAGE_kmod-mt7603e is not set" >> .config

# 5. 生成最终配置
make defconfig
