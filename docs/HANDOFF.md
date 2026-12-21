# 交接：极简精简版代码完成，待刷机实测（2026-12-20）

新对话从 `PERSONAL/projects/eink-todo/` 启动，先读本文件，再读 `docs/需求.md` 和 `docs/决策记录.md`。

## 和琼哥的约定（重要）
- **先出完整方案、得到明确的「开始」再改代码**；回答问题不等于同意动手。只改文档可以先做。
- **git 由琼哥自己提交**，不要 commit / push，改完列出改动的文件。
- 需求里标「待定」的先问琼哥，不要自己拍板。
- PIN 在 `xiaozhi/main/desk/desk_secrets.h`（不进 git），不要写进任何会提交的文件。

## 本次精简改动（2026-12-20）
把设备收敛为**「开机即用的单词磨耳朵机 + 随时小智对话」**：
- **移除**：时钟页（含农历、和风天气、SHTC3 温湿度、3 个时钟专用字库）、待办页、设置页、单词重点词、单词周、单词听完页、对话拦截、音量调节与长按静音。
- **单词逻辑**：单一词表（最多 30 个词，存 `/sdcard/desk/words.json`，自动兼容读取旧版按周格式），每词固定读 **3 遍**、两遍间隔 **2 秒**、顺序无限循环；**BOOT 短按**开始/暂停/继续，**KEY 短按**手动切下一个词。
- **管理入口**：**KEY 长按 2 秒**弹出/关闭管理浮层（二维码 + `http://IP/` + 电量/固件/TF 卡/缺发音，按任意键或 60 秒自动关）。
- **管理网页**：PIN 登录后精简为一张表（`序号 | 单词 | 中文 | 音频状态+选音频 | ↑ ↓ 删`），单行选音频自动按英文命名上传，支持新增、排序与底部批量上传。
- **对话与音量**：随时可唤醒小智（无限制，唤醒自动暂停朗读，说完回单词页）；开机统一设音量 **100**；顶栏显示页签 + 时间 `HH:MM` + WiFi + 电量。

## 单元测试
```bash
cd xiaozhi
c++ -std=c++17 -Wall -Wextra -I main/desk main/desk/words.cc main/desk/test/words_test.cc -o /tmp/words_test && /tmp/words_test
c++ -std=c++17 -Wall -Wextra -I main/desk main/desk/test/upload_path_test.cc -o /tmp/upload_path_test && /tmp/upload_path_test
```

## 编译与刷机
本次删除了多个 `.cc`/`.c` 文件，编译前需先 `idf.py reconfigure`（或直接用 `build.py`）：
```bash
get_idf6
cd ~/AiWorkSpace/PERSONAL/projects/eink-todo/xiaozhi
idf.py reconfigure && idf.py build
idf.py -p /dev/cu.usbmodemXXXX flash monitor
```

## 实测清单
- [ ] 开机直接进单词页，顶部显示时间 `HH:MM`、WiFi、电量（无喇叭图标），音量自动为 100
- [ ] 已有 TF 卡的旧词表（按周格式）能自动加载；读不到卡时退回 `words_list.inc`
- [ ] BOOT 短按：开始读 → 暂停 → 继续；每词读 3 遍、间隔 2 秒，读完 3 遍自动切下一个并循环到底再回第 1 个
- [ ] KEY 短按：播放中立刻切并读下一个词；暂停/未开始时只切画面
- [ ] KEY 长按 2 秒：弹出管理浮层（二维码可扫、底部完整网址、电量/固件/TF 卡/缺发音正确），按任意键或 60 秒后关闭
- [ ] 随时说「你好小智」可直接对话（朗读自动暂停），对话结束回单词页，无任何拦截
- [ ] 管理网页：增删词、↑/↓ 排序、保存后设备立即按新顺序循环；单行「选音频」上传后状态变「有」，批量上传正常
