# 硬件（v2）

> 状态：**已到手**（2026-12-06），已刷微雪基础小智固件，对话可用。v1 的选型和接线见 [归档_v1墨水屏/hardware.md](归档_v1墨水屏/hardware.md)。
> 标「待核对」的数字来自网页资料，还没对照原理图或实物确认，写代码前先核对。

## 板子：微雪 ESP32-S3-RLCD-4.2

| 项 | 参数 | 来源 / 状态 |
|---|---|---|
| 主控 | ESP32-S3-WROOM-1-N16R8：16MB flash + 8MB PSRAM | Zephyr 板卡文档、犀客页面 |
| 屏幕 | 4.2" 全反射 RLCD，**横放 400 宽 × 300 高**，黑白，无背光 | 小智源码 `config.h`（RLCD_WIDTH 400 / HEIGHT 300） |
| 屏幕驱动 IC | ST7305/ST7306 系列（源码没写型号，看初始化命令属于这个系列） | 小智源码自带驱动，型号不影响开发 |
| 触摸 | 本型号没有 | 产品页。同系列 Touch-RLCD-4.2B 有触摸 |
| 音频 | ES8311（播放）+ ES7210（麦克风）+ 8Ω 2W 喇叭（MX1.25 接口）+ 双麦克风 | 小智源码 `config.h` + 微雪资料 |
| RTC | PCF85063A；独立电源接口只支持 PH1.0 可充电 RTC 电池 | 微雪资料 |
| 传感器 | SHTC3 温湿度 | 产品页 |
| 电池 | 可选 18650 版本；容量、充电电流 | **待核对** |
| 按键 | BOOT = GPIO0，小智用它：单击进入或退出对话，双击开关回声消除。**KEY = GPIO18**（低电平有效，内部上拉），小智没用。PWR 是硬件电源键 | BOOT 来自小智源码；KEY 来自微雪示例 `07_Audio_Test/button_bsp.c` |
| I2C 设备 | 共用一组 I2C：SDA=GPIO13，SCL=GPIO14。ES8311 / ES7210（音频）、PCF85063 RTC（0x51）、SHTC3（0x70） | 微雪示例 04、05；SHTC3 读数偏高，示例里减 4℃ |
| TF 卡 | microSD 卡槽，SDMMC **1 线**模式：CMD=GPIO21，CLK=GPIO38，D0=GPIO39，最高 20MHz；**没有插卡检测脚**（只能开机时挂载，插拔后要重启）。这 3 个脚小智的板子代码没占用 | Zephyr 板子定义 `boards/waveshare/esp32s3_rlcd_4_2`（2026-12-07 核对）；2026-12-07 阶段 0 实测：挂载、读文件、播放正常 |
| 刷新速度、功耗 | 官方只说"比墨水屏快、低功耗" | **待实测** |

## 开发环境
- **ESP-IDF 6.1**（`release/v6.1`，装在 `~/esp/esp-idf-v6.1`，用 `get_idf6` 激活）。小智 v2.5 起要求 IDF ≥ 6.0.1，不再支持 5.x；微雪资料里写的“5.5 以上”是旧版本的要求。
- 小智源码在 `xiaozhi/`，分支 `desk`，从 v2.6.0 开出。板子配置在 `main/boards/waveshare/esp32-s3-rlcd-4.2/`，引脚以其中的 `config.h` 为准。
- 进入下载模式（犀客页面写法，待核对）：长按 PWR 关机，按住 BOOT 再单击 PWR 上电，插上 USB 后松开 BOOT。

## 资料
- 微雪 wiki：https://docs.waveshare.com/ESP32-S3-RLCD-4.2
- 资源与文档（原理图、小智源码链接）：https://docs.waveshare.com/ESP32-S3-RLCD-4.2/Resources-And-Documents
- 微雪 ESP-IDF 教程：https://docs.waveshare.com/ESP32-S3-RLCD-4.2/ESP-IDF
- 微雪示例仓库（Apache 2.0）：https://github.com/waveshareteam/ESP32-S3-RLCD-4.2
- 微雪小智教程（含支持板卡表）：https://docs.waveshare.com/ESP32-S3-Touch-AMOLED-1.75/ESP32-AI-Tutorials
- 产品页：https://www.waveshare.net/shop/ESP32-S3-RLCD-4.2.htm
- 犀客 X1（同一块板子上的闭源固件，可参考外壳和功能）：https://xiketeck.com/zh/downloads
- Zephyr 板子定义（含 TF 卡引脚）：https://github.com/zephyrproject-rtos/zephyr/tree/main/boards/waveshare/esp32s3_rlcd_4_2
