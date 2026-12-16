#! /bin/sh
#
# Program  : Install.sh
# Version  : V3.1
# Author   : fengzhenhua
# Email    : fengzhenhua@outlook.com
# Date     : 2026-12-16 13:32
# CopyRight: Copyright (C) 2022-2030 FengZhenhua(冯振华)
# License  : Distributed under terms of the MIT license.
#
# 脚本变量
INS_Share_Fun="$HOME/.Share_Fun"
INS_Share_Url="https://github.com/fungzhenhua/Share_Fun"
INS_EXEPATH="/usr/local/bin"
exits=(
    Share_Fun_Install.sh
    Share_Fun_KeySudo.sh
    Share_Fun_Menu.sh
    Share_Fun_Set.sh
    Share_Fun_Source.sh
    Share_Fun_Weather.sh
)
INS_SCR=(
    archsync.sh
    diary.sh
    Paria.sh
    seewo.sh
    # syndns.sh
    weather.sh
    # zugit.sh
)
# 检测本地库配置
if [ -e "$INS_Share_Fun" ]; then
    files=( "$INS_Share_Fun"/* )
    names=( "${files[@]##*/}" )
    for s in ${exits[@]}; do
        if [[ ! "${names[@]}" =~  "$s" ]]; then
            rm -rf "$INS_Share_Fun"
            git clone $INS_Share_Url $INS_Share_Fun
        fi
    done
else
    git clone $INS_Share_Url $INS_Share_Fun
fi
# 调入私有函数库
source $INS_Share_Fun/Share_Fun_KeySudo.sh
source $INS_Share_Fun/Share_Fun_Menu.sh
# 安装各脚本的依赖
GIT_DEPEND aria2 cmake curl hugo gawk sed curl \
    dnsutils inetutils dnsmasq jq nodejs unzip \
    openssh unison caddy python gawk
#
# 安装本目录下的各脚本
SYN_INS_SOFT(){
    SYN_KEY_GET
    for s in ${INS_SCR[@]}; do
        if [[ $s == *.sh ]]; then
            YES_YN=N
            if [[ "$s" =~ "Paria.sh" ]]; then               # 基于Paria的特殊性，单独安装到系统
                if [[ -e  "/usr/bin/${s%.sh}" ]]; then
                    printf "${s%.sh}已经安装，是否重装 Y/N "; read YES_YN
                else
                    printf "安装脚本 $s  Y/N "; read YES_YN
                fi
                if [[ "$YES_YN" =~ ^[yY]$ ]]; then
                    echo "$SYN_KEY_X" | sudo -S cp ./makepkg.conf /etc/makepkg.conf
                    echo "$SYN_KEY_X" | sudo -S cp ./Paria.sh  /usr/bin/Paria
                    echo "$SYN_KEY_X" | sudo -S chmod 755 /usr/bin/Paria
                    echo "${s%.sh} 安装成功!"
                else
                    echo "${s%.sh} 跳过安装!"
                fi
            else
                if [[ -e  "$INS_EXEPATH/${s%.sh}" ]]; then
                    printf "${s%.sh}已经安装，是否重装 Y/N "; read YES_YN
                else
                    printf "安装脚本 $s  Y/N "; read YES_YN
                fi
                if [[ "$YES_YN" =~ ^[yY]$ ]]; then
                    echo $SYN_KEY_X |sudo -S cp -f ./$s "$INS_EXEPATH/${s%.sh}"
                    echo $SYN_KEY_X |sudo -S chmod 755  "$INS_EXEPATH/${s%.sh}"
                    echo "${s%.sh} 安装成功!"
                else
                    echo "${s%.sh} 跳过安装!"
                fi
            fi
        fi
    done
    unset SYN_KEY_X
}
# 执行安装，每步确认
SYN_INS_SOFT
