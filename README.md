# KentBuddy

本机 macOS 工具：把已安装的 Gemini、ChatGPT（Codex 桌面版）、Grok Bot 三个真实窗口对齐到分区，把同一段话发到勾选窗口**当前打开的对话**，并支持之后的并排对比和交叉验证。

不走 API 计费，复用你已经登录的桌面版会员额度。旧的网页嵌入方案已作废。本仓库不使用 Electron，也不把网页嵌进面板。

macOS 不能把其他应用的窗口真正嵌进自己的窗口。KentBuddy 启动这三个桌面版，再用辅助功能（Accessibility / AXUIElement）把它们的真实窗口对齐到分区。

## 目标应用

| 应用 | Bundle ID |
| --- | --- |
| Gemini.app | `com.google.GeminiMacOS` |
| ChatGPT.app（Codex 桌面版，没有单独的 Codex.app） | `com.openai.codex` |
| Grok Bot.app | `com.anysphere.sand` |
| KentBuddy.app | `com.qidaidongri.KentBuddy` |

## 在 Mac 上打包并打开 KentBuddy.app

需要：

- macOS 13 或更高版本
- Xcode 或 Xcode Command Line Tools（提供 `swift` 和 `codesign`）
- 已安装上面三个桌面应用，并已登录各自账号

在仓库根目录执行：

```bash
chmod +x build-mac-app.sh start-mac.sh
./build-mac-app.sh
```

脚本会：

1. 用 `swift build -c release --scratch-path "${HOME}/Library/Caches/kentbuddy-build"` 在本机编译，避免源码放在云同步盘时 `.build` 出现 `disk I/O error`
2. 组装 `KentBuddy.app`
3. 用 `codesign --force --deep --sign - --identifier com.qidaidongri.KentBuddy` 做本地 ad-hoc 签名

默认输出到仓库父目录的 `KentBuddy.app`。也可以指定输出目录：

```bash
./build-mac-app.sh "$HOME/Applications"
```

打包完成后双击 `KentBuddy.app` 打开。也可以：

```bash
./start-mac.sh
```

或在 Finder 里双击 `启动_AI四分区.command`。它们会先打包，再打开 `KentBuddy.app`。

如需改编译目录，可设置环境变量 `AI_QUAD_SCRATCH_PATH`。

首次打开若被 macOS 拦截，请在 Finder 中对该应用 **右键 → 打开**。

## 辅助功能权限

窗口对齐、读取界面文字、自动填字和发送都依赖辅助功能。未授权时，界面会明确提示「需要辅助功能权限」，不会静默失败。

请把 **KentBuddy** 加入权限列表，不要再只授权终端：

1. 在 KentBuddy 红框里点 **请求辅助功能授权**。系统会弹出原生提示，并打开「辅助功能」页
2. 请确认系统设置标题是 **「辅助功能」**，不是「系统与 App 保护覆盖」
3. 若列表里还没有 KentBuddy，点 **在访达中显示 KentBuddy**，把 `KentBuddy.app` 拖进列表，或点 **+** 添加，并打开开关
4. 回到 KentBuddy。窗口回到前台时会自动重新检查权限，也可以点 **重新检查权限**
5. 若系统仍显示未授权，请完全退出并重新打开 KentBuddy

授权后，KentBuddy 会尝试启动三个桌面版。默认布局是左侧控制台、右侧一整块大区：

- 左侧：本工具控制台，约占屏幕宽度 28%–32%，最小约 360pt
- 右侧：当前标签对应的真实窗口
- 左侧顶部标签：**Gemini** | **ChatGPT** | **Grok Bot** | **并排对比**

点前三个标签之一时，对应真实窗口会对齐到右侧大区并置顶，另外两个窗口先挪开。软件打开期间，你仍可单独打开或拖走某一个桌面版。点 **重新对齐当前窗口** 或 **一键对齐** 可把被拖走的窗口归位。

## 使用流程

1. 用顶部标签切换右侧真实窗口，并在各自窗口里选择机器人或历史对话。
2. 若刚在 ChatGPT 里语音输入，可点 **从 ChatGPT 取草稿**；读不到时用 **从剪贴板粘贴**。
3. 在本工具勾选这次要发给哪几个，输入同一段话，点一次发送。
4. 只发到勾选窗口当前打开的对话，不强制新开对话。没勾选的不动。
5. 不点「并排对比」时，回复仍直接显示在当前真实桌面窗口里。
6. 需要并排看时再点 **并排对比**。三个独立窗口会先挪开，本工具展开显示三列回复。
7. 看完可点回某个模型标签，控制台缩回左侧，对应真实窗口重新对齐到右侧大区。
8. 交叉验证接在对比页之后：整理成回答 A/B/C，可匿名，再发给指定的一个窗口。

读不准或填不进去时，界面会要求重新读取，或让你手动复制/粘贴。空白或失败不会被写成已经读到或已经发出。

ChatGPT 桌面版是 Chromium / WebView 界面。读取草稿时会优先在 `AXWebArea` 里找可写输入框；若输入框自身 `AXValue` 为空，会再合并子节点里的 `AXStaticText`。

## 已知限制

自动填字发送、最新一轮回复提取、真实窗口对齐、ChatGPT 草稿读取，都还需要在 Mac 实机上继续验证。当前实现提供了辅助功能读写和失败退路，但不能在未验证前当作已经可用的自动化。

## 开发与测试

逻辑单测不依赖 AppKit：

```bash
swift test
```

如果源码在云同步盘上，建议同样把测试编译目录放到本机缓存：

```bash
swift test --scratch-path "${HOME}/Library/Caches/kentbuddy-build"
```

覆盖范围包括：勾选发送范围、匿名 A/B/C 模板、左侧控制台与右侧大区坐标、标签切换状态、输入框文字合并。

## 许可证

本仓库使用 [PolyForm Noncommercial License 1.0.0](https://polyformproject.org/licenses/noncommercial/1.0.0/)。完整条款见根目录 `LICENSE`。
