# 交接：阶段 2、3 代码写完，待编译实测（2026-12-07）

新对话从 `PERSONAL/projects/eink-todo/` 启动，先读本文件，再读 `docs/需求.md`（第 2、5、6、7 节）和 `docs/优化方案.html`（第 10 节阶段计划）。

## 和琼哥的约定（重要）
- **先出完整方案、得到明确的「开始」再改代码**；回答问题不等于同意动手。只改文档可以先做。
- **git 由琼哥自己提交**，不要 commit / push，改完列出改动的文件。
- 编译、刷机由琼哥在自己的终端做；这台 Mac 没有电脑端 C++ 编译器（也没有 python3），单元测试也要琼哥跑。
- 需求里标「待定」的先问，不自己拍板。每做完一个功能就能刷给孩子用，不攒大版本。
- PIN 在 `xiaozhi/main/desk/desk_secrets.h`（不进 git），不要写进任何会提交的文件。

## 进度
| 阶段 | 状态 |
|---|---|
| 0 验证 | 完成 |
| 1 单词页磨耳朵 + PIN 网页 + 重点词 | 完成，琼哥实测通过（2026-12-07） |
| 2 设置页 + 网页「今天」「待办模板」 | **代码写完，没编译过** |
| 3 网页「单词周」，词表存 TF 卡 | **代码写完，没编译过** |

## 下一步：琼哥编译、刷机、实测
`config.json` 里加过又去掉了 `CONFIG_LV_USE_QRCODE=y`（和 esp_emote_gfx 里的 qrcodegen 重复定义，链接失败），必须用 `build.py` 编译，并确认 sdkconfig 里它没开。二维码改成在画布上自己画（`desk.cc` 的 `DrawQr`，编码用 esp_emote_gfx 带的 qrcodegen）。编译报错以那边为准，拿错误回来改。

单元测试（逻辑层没变，跑一遍确认）：
```
cd xiaozhi
c++ -std=c++17 -I main/desk main/desk/words.cc main/desk/test/words_test.cc -o /tmp/w && /tmp/w
c++ -std=c++17 -I main/desk main/desk/todo.cc main/desk/test/todo_test.cc -o /tmp/t && /tmp/t
c++ -std=c++17 -I main/desk main/desk/test/upload_path_test.cc -o /tmp/u && /tmp/u
```

测试清单：
- [ ] 待办变成 写字、写单词、预习复习、英语打卡 +「读单词」（阶段 1 的旧存档：今天的勾选丢一次，星星、连续天数保留）
- [ ] 翻页：时钟 → 待办 → 单词 → 设置 → 时钟；设置页 KEY 移光标，最后一项再按回时钟
- [ ] 设置页「管理网页」：二维码能扫开，网址对；断网时显示「还没连上 WiFi」
- [ ] 「音量」：BOOT 30→50→70→90→30，每次读一个 A；重启后音量还在
- [ ] 「重新配网」：显示当前 WiFi 名；BOOT 进入配网
- [ ] 「设备信息」：IP、电量、固件版本、TF 卡剩余、缺发音词数；拔卡开机出现黑条
- [ ] 网页「今天」：加一条（超过 11 个字、生僻字被拦）、删、勾 / 取消；「读单词」不能改；满 8 条被拦
- [ ] 星星 +1 / −1，不会减到 0 以下
- [ ] 临时放开：待办没做完也能在单词页、时钟页进对话；第二天自动取消
- [ ] 待办模板：改了今天不变，第二天按新模板（可以改系统时间或等到次日 04:00）
- [ ] 单词周：上一周 / 这一周 / 下一周切换；上移下移；错的英文、生僻中文被拦；改本周英文后今天进度清零，只改中文不清零
- [ ] 拔卡开机：退回默认模板和固件词表；网页保存时报「读不到 TF 卡」

## 这一节点改了什么（都在 `xiaozhi/main/desk/`）
- `desk.cc`：
  - `admin.h` 的实现：`AdminTodo/AddToday/RemoveToday/ToggleToday/AddStars/SetUnlocked/SaveTemplates`、`CheckText`；
  - `CheckText` 用屏幕的 30px 字库（`CreateClockPage` 里记下）逐字 `lv_font_get_glyph_dsc` 检查，查的时候拿显示锁；所以调用方要在拿 `todo_mutex` **之前**调它（两把锁不嵌套）；
  - 新增 `FixCursor()`（清单变了以后修光标），`SyncWordsItem` 也改用它；
  - 设置页：`kPageSettings`、`set_cursor`、`CreateSettingsLayer`、`UpdateSettingsLayer`；BOOT 调音量（`PlayLetter('A')`）、进配网（先 `StopWeb()`）。设备信息里的 TF 卡剩余、缺发音 5 秒读一次。
- `admin.h`：`MissingGlyphs` 换成 `CheckText(text, max_chars)`（空、超长、缺字一起查）。
- `web.cc`：新增「今天的待办」「单词周」「待办模板」三栏，`POST /today`（`action=add|del|toggle|stars|unlock`）、`POST /templates`（`d0..d6`）、`POST /words`（`week, en0..en9, zh0..zh9`）；出错显示错误页，「返回修改」用浏览器后退保留填的内容。`StopWeb()`。
- `web.h`、`speech.h/.cc`：`StopWeb`、`PlayLetter`。
- 文档：`需求.md` 阶段状态、`优化方案.html` 第 11 版、`刷机.md`（build.py 说明、第 7 节管理网页用法）。

## 已知风险 / 没验证的
- 这一节点的代码没编译过，以琼哥那边的编译结果为准。
- `lv_qrcode_set_size` 等是按仓里 LVGL 头文件写的；二维码位置、各标签的基线是按效果图算的，没看过真机效果。
- 网页登录后的凭证所有浏览器共用一个，服务端不会让它过期（代码里注了 `shortcut:`）。
- 单词页每 250ms 用 `stat` 查一次卡里有没有当前词的发音，开销没实测。
- 外层仓库之前出现过 `bad tree object HEAD`，提醒过琼哥跑 `git fsck`，结果不知道。
