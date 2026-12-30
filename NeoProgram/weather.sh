#! /bin/sh
#
# Program  : weather.sh
# Author   : fengzhenhua
# Email    : fengzhenhua@outlook.com
# Date     : 2026-12-30 09:40
# CopyRight: Copyright (C) 2022-2025 FengZhenhua(冯振华)
# License  : Distributed under terms of the MIT license.
#
# 版本号
WT_VERSION="V3.5"
# 检测私有函数库
INS_Share_Fun="$HOME/.Share_Fun"
INS_Share_Url="https://github.com/fungzhenhua/Share_Fun"
exits=(
    Share_Fun_Install.sh
    Share_Fun_Weather.sh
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
declare -A WT_OPT
for VAR in "${@,,}"; do
    case "$VAR" in
        "-i"|"--install")
            WT_OPT[install]="-I"
        ;;
        "-r"|"--remove")
            WT_OPT[install]="-R"
        ;;
        "-v"|"--version")
            WT_OPT[version]="-V"
        ;;
    esac
done
#=========================安装脚本=========================
SFI_INSTALL "${WT_OPT[install]}" "${0}" "${WT_OPT[version]}" "$WT_VERSION"
# 输出天气、地址信息
case ${1:-} in
    -[uU])
        GetNetWeather
        ;;
    -[aA])
        echo -n $Adprovince
        ;;
    -[cC])
        echo -n $AdCity
        ;;
    -[wW])
        echo -n $AdWeather
        ;;
    -[dD])
        echo -n "$CWTDate"
        ;;
    -dcw|-DCW)
        echo -n "$CWTDate $AdCity $AdWeather"
        ;;
    -cdw|-CDW)
        echo -n "$CWTDate $AdWeather $AdCity"
        ;;
    -cwd|-CWD)
        echo -n "$AdCity $AdWeather $CWTDate"
        ;;
    -cdw|-CDW)
        echo -n "$AdCity $CWTDate $AdWeather"
        ;;
    -wdc|-WDC)
        echo -n "$AdWeather $CWTDate $AdCity"
        ;;
    -wcd|-WCD)
        echo -n "$AdWeather $AdCity $CWTDate"
        ;;
    *)
        echo -n "$CWTDate$AdWeather$AdCity"
        ;;
esac
# #**********************************************************************
# # 本脚本为了方便书写各类脚本及文本时，及时插入时间、日期和IP对应的地理
# # 位置所以您可以结合UltiSnipe片段插件来使用,使用方法为：
# # ~/.vim/bundle/vim-snippets/UltiSnips/all.snippets
# # 追加片段
# #
# ############
# #  Weather #
# ############
# #snippet weather "Weather" im
# #`weather -w`
# #endsnippet
# #snippet city "City" im
# #`weather -c`
# #endsnippet
# #snippet address "Address" im
# #`weather -a`
# #endsnippet
# #snippet dcw "date city weather" im
# #`weather -dcw`   
# #endsnippet
# #snippet dwc "date city weather" im
# #`weather -dwc`   
# #endsnippet
# #snippet wcd "date city weather" im
# #`weather -wcd`   
# #endsnippet
# #snippet wdc "date city weather" im
# #`weather -wdc`   
# #endsnippet
# #snippet cwd "date city weather" im
# #`weather -cwd`   
# #endsnippet
# #snippet cdw "date city weather" im
# #`weather -cdw`   
# #endsnippet
# #snippet dwca "date city weather" im
# #`weather`   
# #endsnippet
# #
# #**********************************************************************
