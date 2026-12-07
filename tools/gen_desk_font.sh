#!/bin/sh
# 生成时钟页的大号数字字体 xiaozhi/main/desk/font_desk_digits_120.c（只含 0-9 : -，1 位黑白）。
# 生成一次、提交进 xiaozhi 的 desk 分支即可；改字号或字体时再跑。
# 依赖：node（用 npx 运行 lv_font_conv）。字体：Montserrat SemiBold（OFL 许可）。
set -e
ROOT=$(cd "$(dirname "$0")/.." && pwd)
CACHE="$ROOT/tools/.cache"
TTF="$CACHE/Montserrat-SemiBold.ttf"
mkdir -p "$CACHE"
[ -f "$TTF" ] || curl -fL -o "$TTF" https://github.com/JulietaUla/Montserrat/raw/master/fonts/ttf/Montserrat-SemiBold.ttf
npx -y lv_font_conv@1.5.3 --no-compress --no-prefilter --format lvgl --bpp 1 --size 120 \
  --font "$TTF" -r 0x2D,0x30-0x3A \
  --lv-include lvgl.h --lv-font-name font_desk_digits_120 \
  -o "$ROOT/xiaozhi/main/desk/font_desk_digits_120.c"
echo "OK: xiaozhi/main/desk/font_desk_digits_120.c"
