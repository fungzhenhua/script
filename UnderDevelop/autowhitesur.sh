#! /bin/sh
#
# Program  : autowhitesur.sh
# Author   : fengzhenhua
# Email    : fengzhenhua@outlook.com
# Date     : 2026-12-17 16:07
# CopyRight: Copyright (C) 2022-2030 Zhen-Hua Feng(冯振华)
# License  : Distributed under terms of the MIT license.
#
# 调入私有函数库
source ~/.Share_Fun/Share_Fun_KeySudo.sh
#
# 脚本版本号
THM_VERSION="V1.1"
#
THM_DIR="$HOME/WhiteSurTheme"
THM_WD=$(fastfetch -s display --format json | jq -r '.[0].result[0].output | "\(.width)x\(.height)"')
# 创建目录
if [[ ! -e "$THM_DIR" ]]; then
    mkdir -p "$THM_DIR"
fi
# 下载主题
if [[ ! -e "$THM_DIR/grub2-themes" ]]; then
    git clone https://github.com/vinceliuice/grub2-themes.git  "$THM_DIR"/grub2-themes
fi
if [[ ! -e "$THM_DIR/WhiteSur-gtk-theme" ]]; then
    git clone https://github.com/vinceliuice/WhiteSur-gtk-theme.git --depth=1 "$THM_DIR"/WhiteSur-gtk-theme
fi
if [[ ! -e "$THM_DIR/WhiteSur-icon-theme" ]]; then
    git clone https://github.com/vinceliuice/WhiteSur-icon-theme.git --depth=1 "$THM_DIR"/WhiteSur-icon-theme
fi
if [[ ! -e "$THM_DIR/WhiteSur-wallpapers" ]]; then
    git clone https://github.com/vinceliuice/WhiteSur-wallpapers.git "$THM_DIR"/WhiteSur-wallpapers
fi
# 安装通用主题
SYN_KEY_GET
echo $SYN_KEY_X |sudo "$THM_DIR"/WhiteSur-icon-theme/install.sh
echo $SYN_KEY_X |sudo "$THM_DIR"/WhiteSur-gtk-theme/tweaks.sh -g
# 安装本地主题
if pgrep -x firefox >/dev/null; then
    printf "Firefox 正在运行, 是否关闭并安装firefox主题 Y/N"; read YES_YN
    if [[ "$YES_YN" =~ ^[yY]$ ]]; then
        pkill -TERM -x firefox
        sleep 2
        pgrep -x firefox >/dev/null && pkill -KILL -x firefox
        "$THM_DIR"/WhiteSur-gtk-theme/tweaks.sh -f alt
    else
        echo "Firefox主题跳过安装，请手动执行安装： tweaks.sh -g"
    fi
fi
case "$THM_WD" in
    "3840x2160")
        "$THM_DIR"/WhiteSur-gtk-theme/install.sh --shell -i apple -HD -c light
        "$THM_DIR"/WhiteSur-wallpapers/install-wallpapers.sh -s 4k
    ;;
    "2560x1440")
        "$THM_DIR"/WhiteSur-gtk-theme/install.sh --shell -i apple -HD -c light
        "$THM_DIR"/WhiteSur-wallpapers/install-wallpapers.sh -s 2k
    ;;
    *)
        "$THM_DIR"/WhiteSur-gtk-theme/install.sh --shell -i apple
        "$THM_DIR"/WhiteSur-wallpapers/install-wallpapers.sh
    ;;
esac
#
# 安装插件
echo $SYN_KEY_X |paru --needed --noconfirm -S gnome-browser-connector \
    gnome-shell-extension-hidetopbar-git \
    gnome-shell-extension-dash-to-dock \
    gnome-shell-extension-kimpanel-git \
    gnome-shell-extension-blur-my-shell
#
unset SYN_KEY_X
#
# 设置主题
gsettings set org.gnome.desktop.interface cursor-theme 'WhiteSur-cursors'
gsettings set org.gnome.desktop.interface icon-theme 'WhiteSur'
# gsettings set org.gnome.shell.extensions.user-theme name 'WhiteSur-Light'
gsettings set org.gnome.desktop.interface gtk-theme 'WhiteSur-Light'
gsettings set org.gnome.desktop.background picture-options 'zoom'
