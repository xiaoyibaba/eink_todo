#!/bin/sh
# 单词发音的两步辅助（流程见 docs/需求.md 第 3 节「发音」）：
#
#   tools/speech.sh txt <输出目录> <单词> [<单词> ...]
#       每个单词生成一个 txt（jacket.txt 里只写 jacket），给 tts-vue 的「批量」模式导入；
#       它会按 txt 文件名输出 jacket.mp3。字母也一样：tools/speech.sh txt out A B C ...
#
#   tools/speech.sh ogg <目录>
#       把目录里的 mp3 / wav 都转成设备能播的 ogg/opus（16kHz 单声道），文件名不变（jacket.ogg），
#       放在同一个目录。之后在管理网页上传，或用读卡器拷进 TF 卡：单词放 words/，字母放 letters/。
#
# 依赖：ffmpeg（brew install ffmpeg）。
set -e

usage() { sed -n '2,12p' "$0" | sed 's/^# \{0,1\}//'; exit 1; }

case "$1" in
  txt)
    [ $# -ge 3 ] || usage
    out=$2; shift 2
    mkdir -p "$out"
    for w in "$@"; do
      printf '%s' "$w" > "$out/$w.txt"
      echo "$out/$w.txt"
    done
    ;;
  ogg)
    [ $# -eq 2 ] || usage
    command -v ffmpeg >/dev/null || { echo "没装 ffmpeg：brew install ffmpeg"; exit 1; }
    n=0
    for f in "$2"/*.mp3 "$2"/*.wav; do
      [ -e "$f" ] || continue
      o="${f%.*}.ogg"
      # 和小智自带的 popup.ogg 同格式；帧长 60ms 和小智的 OPUS_FRAME_DURATION_MS 一致
      ffmpeg -loglevel error -y -i "$f" -ac 1 -ar 16000 -c:a libopus -b:a 24k -frame_duration 60 "$o"
      echo "$o（$(wc -c < "$o" | tr -d ' ') 字节）"
      n=$((n + 1))
    done
    [ $n -gt 0 ] || { echo "$2 里没有 mp3 / wav"; exit 1; }
    ;;
  *) usage ;;
esac
