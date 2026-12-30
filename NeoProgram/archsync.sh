#! /bin/bash
#
# Program  : archsync.sh
# Author   : fengzhenhua
# Email    : fengzhenhua@outlook.com
# Date     : 2026-12-29 18:21
# CopyRight: Copyright (C) 2022-2030 Zhen-Hua Feng(冯振华)
# License  : Distributed under terms of the MIT license.
#
# 版本号
DY_VERSION="V2.9"
# 检测私有函数库
INS_Share_Fun="$HOME/.Share_Fun"
INS_Share_Url="https://github.com/fungzhenhua/Share_Fun"
exits=(
    Share_Fun_Install.sh
    Share_Fun_KeySudo.sh
    Share_Fun_Menu.sh
)
if [ -e "$INS_Share_Fun" ]; then
    files=( "$INS_Share_Fun"/* )
    names=( "${files[@]##*/}" )
    for s in ${exits[@]}; do
        if [[ ! "${names[@]}" =~  "$s" ]]; then
            rm -rf "$INS_Share_Fun"
            git clone $INS_Share_Url $INS_Share_Fun
        else
            source $INS_Share_Fun/$s
        fi
    done
else
    git clone $INS_Share_Url $INS_Share_Fun
fi
# 关联数组获取参数变量
declare -A ASY_OPT
for VAR in "${@,,}"; do
    case "$VAR" in
        "-i"|"--install")
            ASY_OPT[install]="-I"
        ;;
        "-r"|"--remove")
            ASY_OPT[install]="-R"
        ;;
        "-v"|"--version")
            ASY_OPT[version]="-V"
        ;;
        "-b"|"--build")
            ASY_OPT[build]="-B"
        ;;
        "-p"|"--pacman")
            ASY_OPT[pacman]="-P"
        ;;
        "-n"|"--neovim")
            ASY_OPT[neovim]="-N"
        ;;
    esac
done
# 保存脚本变量
SFI_INSTALL "${ASY_OPT[install]}" "${0}" "${ASY_OPT[version]}" "$DY_VERSION"
#=========================安装脚本=========================
# 脚本变量
ASY_PACMAN_PKG="/var/cache/pacman/pkg"
ASY_PACMAN_SYNC="/var/lib/pacman/sync"
ASY_NEOVIM_CFG="$HOME/.config/nvim"
ASY_NEOVIM_DAT="$HOME/.local/share/nvim"
ASY_MACHINE_ID="$(cat /etc/machine-id)@$(date +%s)"
ASY_LOCAL="arch_update"
# 检测发行版, 当前只支持ArchLinux缓存升级
source /etc/os-release
if [ "${ID:-}" != "arch" ]; then
    echo "非ArchLinux系统, 暂不支持离线升级!"
    exit 1
fi
# 检测是否插入U盘，插入则建立U盘内容列表
USB_REMORT="/run/media/$USER" # udisks2 默认u盘挂载点
unset USB_ARR
if [ -e $USB_REMORT ]; then
    USB_ARR=($(lsblk -o UUID,MOUNTPOINT | grep "/run/media/"|awk '{print $2}'))
fi
if [[ "${#USB_ARR[*]}" -eq 0 ]]; then
    echo "${ASY_VERSION} 未检测到U盘， 请插入U盘后重试!"
    exit 1
fi
# 执行任务
#
if [[ ${ASY_OPT[build]} == "-B" ]]; then
    # 创建升级源：用本地软件库创建升级源
    NEO_LIST "${USB_ARR[@]}" 1
    ASY_SOURCE="$EDFILE/$ASY_LOCAL/$(cat /etc/machine-id)_SOURCE"
    # 如果本地缓存目录不存在则新建
    if [ -e "$ASY_SOURCE" ]; then
        printf "\n早些时间的源已存在，是否需要备份 Y/N "; read YES_NO  # 列出目录供用户选择
        if [[ "$YES_NO" =~ ^[yY]$ ]]; then
            mv -T "$ASY_SOURCE" "${ASY_SOURCE%/*}/$(date +%s)@${ASY_SOURCE##*/}"
        else
            rm -rf -- "$ASY_SOURCE"
        fi
    fi
    mkdir -p "$ASY_SOURCE"
    # 检测本机是否达到最新状态
    echo ""                                                             # 先换行
    echo "打包备份Pacman缓存到$ASY_SOURCE"
    SYN_KEY_GET
    echo $SYN_KEY_X |sudo tar -cf  "${ASY_SOURCE}/${ASY_MACHINE_ID}_pkg.tar" -C "${ASY_PACMAN_PKG}" .
    echo $SYN_KEY_X |sudo tar -cf  "${ASY_SOURCE}/${ASY_MACHINE_ID}_sync.tar" -C "${ASY_PACMAN_SYNC}" .
    unset SYN_KEY_X
    echo "本地Pacman缓存创建成功!"
elif [[ ${ASY_OPT[pacman]} == "-P" ]]; then
    # 离线升级：逐盘检测是否存在缓存升级目录, 如果检测到则询问是否执行升级
    i=0
    while [[ $i -lt "${#USB_ARR[*]}" ]]; do
        if [ -d "${USB_ARR[$i]}/$ASY_LOCAL" ]; then
            # 选择源, 使用for而不是ls因为，若使用ls, 则匹配*_SOURCE时，若没有对应量，会有一个字面意思的*_SOURCE
            ASY_SOURCES=()
            for s in "${USB_ARR[$i]}/$ASY_LOCAL"/*_SOURCE; do
                if [ -d "$s" ] && [[ "${s##*/}" !=  *$(cat /etc/machine-id)_SOURCE* ]]; then # 排除本机自升级
                    ASY_SOURCES+=("$s")
                fi
            done
            case ${#ASY_SOURCES[@]} in
                0)
                    echo "本盘未找到升级源，退出!"
                    let i+=1; continue
                    ;;
                1)
                    ASY_SOURCE="${ASY_SOURCES[0]}"
                    ;;
                *)
                    NEO_LIST "${ASY_SOURCES[@]}" 1
                    ASY_SOURCE="$EDFILE"
                    echo ""
                    ;;
            esac
            printf "检测到升级缓存盘 ${USB_ARR[$i]}, 是否选择 Y/N "; read YES_NO  # 列出目录供用户选择
            if [[ "$YES_NO" =~ ^[yY]$ ]]; then
                printf "是否备份本机缓存 Y/N "; read YES_BAK                      # 列出目录供用户选择
                if [[ "$YES_BAK" =~ ^[yY]$ ]]; then
                    ASY_PACMAN_BAK="${ASY_SOURCE%/*}/$ASY_MACHINE_ID"
                    if [ ! -e  "$ASY_PACMAN_BAK" ]; then                          # 只在第一次执行时备份此目录
                        mkdir -p "$ASY_PACMAN_BAK"
                    fi
                    SYN_KEY_GET
                    echo $SYN_KEY_X |sudo tar -cf  "${ASY_PACMAN_BAK}/${ASY_MACHINE_ID}_pkg_bak.tar" -C "${ASY_PACMAN_PKG}" .
                    echo $SYN_KEY_X |sudo tar -cf  "${ASY_PACMAN_BAK}/${ASY_MACHINE_ID}_sync_bak.tar" -C "${ASY_PACMAN_SYNC}" .
                    unset SYN_KEY_X
                    echo "本地Pacman缓存备份完毕!"
                fi
                SYN_KEY_GET
                for f in ${ASY_SOURCE}/*_pkg.tar; do
                    echo $SYN_KEY_X |sudo tar -xf  "$f" -C "${ASY_PACMAN_PKG}"
                done
                for s in ${ASY_SOURCE}/*_sync.tar; do
                    echo $SYN_KEY_X |sudo tar -xf  "$s" -C "${ASY_PACMAN_SYNC}"
                done
                unset SYN_KEY_X
                echo "更新缓存完毕，请手动运行更新命令： sudo pacman -Syu"
                break
            else
                echo "未执行任何操作，安全退出!"
                exit 0
            fi
        fi
        let i+=1
    done
fi
