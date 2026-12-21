# eink-todo

给孩子用的桌面英语单词机（带小智 AI 语音对话）。个人项目。
- **v2（当前，2026-12-06 起，2026-12-20 精简重构）**：微雪 ESP32-S3-RLCD-4.2（4.2" 反射屏 + 喇叭麦克风），固件基于开源小智 xiaozhi-esp32 fork。实测后做减法，专注 **英语单词磨耳朵（开机即用）+ 随时小智对话**；移除时钟页、待办页、设置页、重点词与静音/调音量。
- v1（已归档）：DIY 7.5" 墨水屏 + XIAO ESP32S3，硬件没下单。名字 eink-todo 是那时起的。

## 目录
- `docs/` — 先看 `需求.md`（v2）、`hardware.md`（v2）、`决策记录.md`（方案演进）、`刷机.md`（编译、刷机、配网步骤）。`归档_v1墨水屏/` 是 v1 归档
- `xiaozhi/` — 小智源码，独立 git 仓，被 `.gitignore` 排除；在 `desk` 分支上改。自有代码集中在 `main/desk/`
- `firmware/` — **v1 固件**（PlatformIO），已停止开发
- `hardware/` — v1 接线图；v2 外壳参考文件（`enclosure/`）
- `tools/` — 辅助脚本：`speech.sh` 生成 tts-vue 批量 txt 并把 mp3/wav 转 ogg(opus)；`gen_desk_font.sh` 生成 LVGL 字库

## 约定
- 硬件参数以 `docs/hardware.md` 为准，标「待核对」的先核对再用，没定的别假设。
- 需求里标「待定」的先问琼哥，不要自己拍板。
- 改代码前先出完整方案、得到明确「开始」再动手；git 由琼哥自己提交。
- WiFi 密码、PIN 等敏感信息不进仓（`xiaozhi/main/desk/desk_secrets.h` 已 gitignore）。
