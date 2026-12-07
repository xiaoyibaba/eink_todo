#!/bin/sh
# 生成 desk 各页面用的字体，输出到 xiaozhi/main/desk/（1 位黑白，只含用到的字）：
#   font_desk_digits_120.c  时间大数字（0-9 : -）
#   font_desk_num_28.c      底部三格的数字（0-9 - ° %）
#   font_desk_zh_22.c       中文 22px：GB2312 全部字符 + ASCII（各页固定文字、对话字幕）
#   font_desk_en_84/60/44.c 单词页的英文（ASCII）
#   font_desk_weather_32.c  和风天气图标；码点 = 0xE000 + 天气代码（如 101 多云 → 0xE065）
# 生成一次、提交进 xiaozhi 的 desk 分支即可；改字号、字体或加字时再跑。
# 依赖：node（用 npx 运行 lv_font_conv）。字体：Montserrat SemiBold、Noto Sans SC（OFL），qweather-icons（CC BY 4.0）。
set -e
ROOT=$(cd "$(dirname "$0")/.." && pwd)
CACHE="$ROOT/tools/.cache"
OUT="$ROOT/xiaozhi/main/desk"
MONT="$CACHE/Montserrat-SemiBold.ttf"
NOTO="$CACHE/NotoSansSC-wght.ttf"
QW_VER=1.8.0
QW="$CACHE/qweather"
mkdir -p "$CACHE" "$QW"
[ -f "$MONT" ] || curl -fL -o "$MONT" https://github.com/JulietaUla/Montserrat/raw/master/fonts/ttf/Montserrat-SemiBold.ttf
[ -f "$NOTO" ] || curl -fL -o "$NOTO" "https://github.com/google/fonts/raw/main/ofl/notosanssc/NotoSansSC%5Bwght%5D.ttf"
[ -f "$QW/qweather-icons.ttf" ] || curl -fL -o "$QW/qweather-icons.ttf" https://cdn.jsdelivr.net/npm/qweather-icons@$QW_VER/font/fonts/qweather-icons.ttf
[ -f "$QW/qweather-icons.json" ] || curl -fL -o "$QW/qweather-icons.json" https://cdn.jsdelivr.net/npm/qweather-icons@$QW_VER/font/qweather-icons.json

CONV="npx -y lv_font_conv@1.5.3 --no-compress --no-prefilter --format lvgl --bpp 1 --lv-include lvgl.h"

$CONV --size 120 --font "$MONT" -r 0x2D,0x30-0x3A \
  --lv-font-name font_desk_digits_120 -o "$OUT/font_desk_digits_120.c"

$CONV --size 28 --font "$MONT" -r 0x25,0x2D,0x30-0x39,0xB0 \
  --lv-font-name font_desk_num_28 -o "$OUT/font_desk_num_28.c"

# 界面上的固定文字 + 农历用字 + 空气质量等级 + 实况天气的全部文字（和风天气 /v7/weather/now 的 text）
ZH="时钟星期日一二三四五六七八九十农历闰正冬腊月初廿二三空气质量优良轻度中重严污染室内温湿通州"
ZH="$ZH晴多云少间阴阵雨强雷伴有冰雹小大极端降毛细暴特冻到夹雪天薄雾霾扬沙浮尘浓热冷未知℃°·"
# 待办页：底栏、对话被拦的提示框
ZH="$ZH待办完成连续★还差项做就能聊，"
# 单词页：标签、锁住提示、底栏
ZH="$ZH单词新复习前学今的说「考我」"
# 对话页：小智的回答、孩子说的话是任意文字 → 收 GB2312 全部字符（约 7600 个，固件多 0.5MB 左右）
GB2312=$(node -e '
const d = new TextDecoder("gb2312"); let s = "";
for (let hi = 0xA1; hi <= 0xF7; hi++) {
  if (hi >= 0xAA && hi <= 0xAF) continue;  // 空区
  for (let lo = 0xA1; lo <= 0xFE; lo++) { const c = d.decode(Uint8Array.of(hi, lo)); if (c.length === 1 && c !== "�") s += c; }
}
process.stdout.write(s);')
ZH="$ZH$GB2312"
$CONV --size 22 --font "$NOTO" -r 0x20-0x7E --symbols "$ZH" \
  --lv-font-name font_desk_zh_22 -o "$OUT/font_desk_zh_22.c"

# 单词页：英文三个字号（按单词长度选），只要 ASCII
for s in 84 60 44; do
  $CONV --size $s --font "$MONT" -r 0x20-0x7E --lv-font-name font_desk_en_$s -o "$OUT/font_desk_en_$s.c"
done

# 只取实况天气会用到的图标（不要 -fill 和预警图标），码点挪到 0xE000 + 代码，程序里不用查表
RANGES=$(node -e '
const j = require(process.argv[1]);
const codes = Object.keys(j).filter(k => /^\d+$/.test(k) && +k < 1000);
console.log(codes.map(k => "0x" + j[k].toString(16) + "=>0x" + (0xE000 + +k).toString(16)).join(","));
' "$QW/qweather-icons.json")
$CONV --size 32 --font "$QW/qweather-icons.ttf" -r "$RANGES" \
  --lv-font-name font_desk_weather_32 -o "$OUT/font_desk_weather_32.c"

echo "OK: $OUT/font_desk_*.c"
