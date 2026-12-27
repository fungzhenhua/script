#! /bin/sh
#
# Program  : weather.sh
# Author   : fengzhenhua
# Email    : fengzhenhua@outlook.com
# CopyRight: Copyright (C) 2022-2025 FengZhenhua(冯振华)
# License  : Distributed under terms of the MIT license.
# Version  : V3.0
# Date     : 2025-03-26 00:42
#
# 调入私有函数库
source ~/.Share_Fun/Share_Fun_Install.sh
source ~/.Share_Fun/Share_Fun_Weather.sh
# 版本号
WT_VERSION="V3.1"
# 关联数组获取参数变量
declare -A WT_OPT
for VAR in "$@"; do
    case "$VAR" in
        "-i"|"-I"|"--install")
            WT_OPT[install]="-I"
        ;;
        "-v"|"-V"|"--version")
            WT_OPT[version]="-V"
        ;;
    esac
done
#=========================安装脚本=========================
SFI_INSTALL "${WT_OPT[install]}" "${0}" "${WT_OPT[version]}" "$WT_VERSION"
# 输出天气、地址信息
case ${1:-} in
    -[uU]|--update|--UPDATE)
        SelfUpdate
        ;;
    -[fF])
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
