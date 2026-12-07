# eink-todo

给孩子用的桌面学习小设备。个人项目。
- **v2（当前，2026-12-06 起）**：微雪 ESP32-S3-RLCD-4.2（4.2" 反射屏 + 喇叭麦克风），固件基于开源小智 xiaozhi-esp32 fork。功能依次是：日期时间 → 待办 → 英语单词 → 小智对话 → 宠物。
- v1（已归档）：DIY 7.5" 墨水屏 + XIAO ESP32S3，硬件没下单。名字 eink-todo 是那时起的。

## 目录
- `docs/` — 先看 `需求.md`（v2）、`hardware.md`（v2）、`决策记录.md`（为什么换方案）、`刷机.md`（编译、刷机、配网步骤）。`归档_v1墨水屏/` 是 v1 的需求、硬件、模拟器文档和截图
- `xiaozhi/` — 小智源码，独立 git 仓，被 `.gitignore` 排除；在它自己的分支上改。自己的代码集中放在它里面的独立目录（如 `main/desk/`）
- `firmware/` — **v1 固件**（PlatformIO：`lib/core` 业务代码，`src/sim` 模拟器，`src/esp32` 真机，`wokwi/` 仿真）。不再开发，`lib/core` 的待办 / 星星 / 连续天数规则和单元测试供 v2 参考移植
- `hardware/` — v1 接线图；v2 的外壳文件以后也放这里
- `tools/` — v1 辅助脚本：`build_assets.py` 生成字库 / 图标，`wokwi_frames.py` 还原 Wokwi 屏幕画面

## 约定
- 硬件参数以 `docs/hardware.md` 为准，标「待核对」的先核对再用，没定的别假设。
- 需求里标「待定」的先问琼哥，不要自己拍板。
- 孩子在等：每做完一个功能就能刷机给他用，不攒大版本。
- WiFi 密码、API Key 等不进仓。v1 的写在 `firmware/include/secrets.h`（已 gitignore）。
