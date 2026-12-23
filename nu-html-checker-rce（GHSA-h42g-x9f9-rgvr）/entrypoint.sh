#!/bin/sh
set -e

# 动态 flag：平台按实例注入 LAB_FLAG=hexc2{...}；本地没传时随机兜底（保持格式一致）
FLAG="${LAB_FLAG}"
if [ -z "$FLAG" ]; then
    HEX=$(od -An -tx1 -N8 /dev/urandom | tr -d ' \n')
    FLAG="hexc2{$(printf %s "$HEX" | cut -c1-4)-$(printf %s "$HEX" | cut -c5-8)-$(printf %s "$HEX" | cut -c9-12)-$(printf %s "$HEX" | cut -c13-16)}"
fi
printf '%s\n' "$FLAG" > /flag
chmod 644 /flag

# Nu Html Checker Web 服务（默认 8888；绑 0.0.0.0 供容器外访问）
exec java -Dnu.validator.servlet.bind-address=0.0.0.0 -cp /vnu.jar nu.validator.servlet.Main 8888
