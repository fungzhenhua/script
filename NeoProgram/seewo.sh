#! /bin/sh
#
# Program  : seewo.sh
# Author   : fengzhenhua
# Email    : fengzhenhua@outlook.com
# Date     : 2026-12-29 18:22
# CopyRight: Copyright (C) 2026-2030 Zhen-Hua Feng(冯振华)
# License  : Distributed under terms of the MIT license.
# Seewo Board Synthesizer: Automated Teaching Whiteboard Content Compiler
#
# 版本号
SW_VERSION="V2.1"
# 检测私有函数库
INS_Share_Fun="$HOME/.Share_Fun"
INS_Share_Url="https://github.com/fungzhenhua/Share_Fun"
exits=(
    Share_Fun_Install.sh
    Share_Fun_KeySudo.sh
    Share_Fun_Menu.sh
    Share_Fun_Set.sh
    Share_Fun_Source.sh
    Share_Fun_Weather.sh
)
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
source $INS_Share_Fun/Share_Fun_Menu.sh
source $INS_Share_Fun/Share_Fun_Install.sh
# 关联数组获取参数变量
declare -A SW_OPT
for VAR in "${@,,}"; do
    case "$VAR" in
        "-i"|"--install")
            SW_OPT[install]="-I"
        ;;
        "-r"|"--remove")
            DY_OPT[install]="-R"
        ;;
        "-v"|"--version")
            SW_OPT[version]="-V"
        ;;
    esac
done
#=========================安装脚本=========================
SFI_INSTALL "${SW_OPT[install]}" "${0}" "${SW_OPT[version]}" "$SW_VERSION"
# 安装依赖
GIT_DEPEND imagemagick
# 输出PDF文件命名
if [[ ${SW_ARGS[1]} == "" ]]; then
    OUTNAME=${PWD##*/}
else
    OUTNAME=${SW_ARGS[1]}
fi
shopt -s globstar nullglob # globstar 确保目录穿透深度，nullglob 确保没有匹配到文件，通配符返回空
SW_FILES=( **/*.{png,jpg,jpeg} )
shopt -u globstar nullglob # 恢复默认设置
# 如果未发现图片则不执行操作，发现图片则合成pdf
if [ ${#SW_FILES[@]} -gt 0 ]; then
    readarray -t sorted < <(printf '%s\n' "${SW_FILES[@]}" | sort -V)
    magick "${sorted[@]}" "./${OUTNAME}.pdf"
else
    echo "当前目录及各级子目录内均未发现PNG、JPG和JPEG格式图片，不执行合成操作!"
fi
