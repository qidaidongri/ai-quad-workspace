#if os(macOS)
import SwiftUI
import AIQuadCore

struct QuadControlView: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("左侧控制台")
                    .font(.title2.weight(.semibold))
                Text("右侧大区显示当前标签对应的真实窗口。请在该窗口里选择机器人或历史对话。回复默认仍显示在真实窗口里。")
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)

                selectionBlock
                promptBlock
                actionBlock
                statusBlock
                fallbackBlock
            }
            .padding(16)
        }
    }

    private var selectionBlock: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("这次发给谁")
                .font(.headline)
            ForEach(DesktopAppID.allCases) { app in
                Toggle(isOn: binding(for: app)) {
                    Text("\(app.displayName)  ·  \(app.bundleIdentifier)")
                }
            }
            Text("没勾选的窗口不会被填写或发送。")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private var promptBlock: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("同一段话")
                .font(.headline)
            HStack(spacing: 8) {
                Button("从 ChatGPT 取草稿") {
                    model.takeChatGPTDraft()
                }
                Button("从剪贴板粘贴") {
                    model.pasteFromClipboard()
                }
            }
            TextEditor(text: $model.prompt)
                .font(.body)
                .frame(minHeight: 120)
                .overlay(
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(Color.secondary.opacity(0.3))
                )
        }
    }

    private var actionBlock: some View {
        HStack(spacing: 8) {
            Button("发送到勾选窗口") {
                model.sendPrompt()
            }
            .disabled(model.isBusy || !SendTargeting.canSend(prompt: model.prompt, selection: model.selection))
            .keyboardShortcut(.return, modifiers: [.command])

            Button("重新对齐当前窗口") {
                model.realignCurrentWindow()
            }
            .disabled(model.isBusy)

            Button("一键对齐") {
                model.alignCurrentDesktopTab()
            }
            .disabled(model.isBusy)

            Button("复制输入") {
                model.copyPromptToClipboard()
            }
        }
    }

    private var statusBlock: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("窗口状态")
                .font(.headline)
            ForEach(DesktopAppID.allCases) { app in
                let status = model.statuses[app] ?? AppRuntimeStatus(app: app)
                VStack(alignment: .leading, spacing: 4) {
                    Text(app.displayName)
                        .font(.subheadline.weight(.semibold))
                    Text(statusLine(status))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(status.lastAction)
                        .font(.caption)
                    if status.lastReadCount > 0 {
                        Text("最近一次读到 \(status.lastReadCount) 字")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                    HStack {
                        Button("重新读取") {
                            model.reread(app)
                        }
                        Button("复制回复") {
                            model.copyReply(app)
                        }
                    }
                    .font(.caption)
                }
                .padding(8)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.secondary.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 8))
            }
        }
    }

    private var fallbackBlock: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("读不准时的手动退路")
                .font(.headline)
            Text("如果自动读取失败，请从对应桌面窗口复制这一轮回复，粘贴到下面。空白不会被当成已经读到。")
                .font(.caption)
                .foregroundStyle(.secondary)
            ForEach(DesktopAppID.allCases) { app in
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(app.displayName) 手动粘贴")
                        .font(.caption)
                    TextEditor(text: manualBinding(for: app))
                        .frame(minHeight: 56)
                        .overlay(
                            RoundedRectangle(cornerRadius: 6)
                                .stroke(Color.secondary.opacity(0.3))
                        )
                    Button("采用这段手动回复") {
                        model.applyManualReply(app)
                    }
                    .font(.caption)
                }
            }
        }
    }

    private func binding(for app: DesktopAppID) -> Binding<Bool> {
        Binding(
            get: { model.selection.isSelected(app) },
            set: { model.setSelected(app, $0) }
        )
    }

    private func manualBinding(for app: DesktopAppID) -> Binding<String> {
        Binding(
            get: { model.manualReplyDrafts[app] ?? "" },
            set: { model.manualReplyDrafts[app] = $0 }
        )
    }

    private func statusLine(_ status: AppRuntimeStatus) -> String {
        let installed = status.installed ? "已安装" : "未检测到安装"
        let running = status.running ? "运行中" : "未运行"
        let aligned = status.aligned ? "已对齐" : "未对齐"
        return "\(installed) · \(running) · \(aligned)"
    }
}
#endif
