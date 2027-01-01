#if os(macOS)
import SwiftUI
import AIQuadCore

struct ComparisonView: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("并排对比")
                    .font(.title2.weight(.semibold))
                Spacer()
                Button("交叉验证") {
                    model.openCrossValidation()
                }
                Button("回到当前模型") {
                    model.returnToSplit()
                }
            }

            HStack(spacing: 8) {
                ForEach(DesktopAppID.allCases) { app in
                    Button(app.displayName) {
                        model.selectTab(app)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(model.session.selectedTab == app ? .accentColor : .gray)
                }
            }

            Text("下面三列是各自这一轮的回复。对比页是额外视图，关掉后仍可在三个真实窗口里继续看原对话。")
                .font(.caption)
                .foregroundStyle(.secondary)

            HStack(alignment: .top, spacing: 10) {
                ForEach(DesktopAppID.allCases) { app in
                    replyColumn(app)
                }
            }
        }
        .padding(16)
    }

    private func replyColumn(_ app: DesktopAppID) -> some View {
        let status = model.statuses[app] ?? AppRuntimeStatus(app: app)
        let text = model.repliesForComparison[app] ?? ""
        let highlighted = model.session.focusedApp == app

        return VStack(alignment: .leading, spacing: 8) {
            Text("回答 \(app.answerLetter) · \(app.displayName)")
                .font(.headline)
            reliabilityLabel(status.lastReply, manual: model.manualReplyDrafts[app] ?? "")
            ScrollView {
                Text(text.isEmpty ? "（还没有读到回复）" : text)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .textSelection(.enabled)
            }
            HStack {
                Button("重新读取") { model.reread(app) }
                Button("复制") { model.copyReply(app) }
            }
            .font(.caption)
        }
        .padding(10)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(highlighted ? Color.accentColor.opacity(0.08) : Color.secondary.opacity(0.06))
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(highlighted ? Color.accentColor : Color.clear, lineWidth: 2)
        )
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    @ViewBuilder
    private func reliabilityLabel(_ capture: ReplyCapture, manual: String) -> some View {
        if !manual.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            Text("来源：手动粘贴")
                .font(.caption)
                .foregroundStyle(.secondary)
        } else {
            switch capture {
            case .extracted:
                Text("来源：自动提取，仍建议核对原窗口")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            case .uncertain(let reason, _):
                Text("未确认：\(reason)")
                    .font(.caption)
                    .foregroundStyle(.orange)
            case .unreadable(let reason):
                Text("未读取：\(reason)")
                    .font(.caption)
                    .foregroundStyle(.red)
            }
        }
    }
}
#endif
