#if os(macOS)
import SwiftUI
import AIQuadCore

struct CrossValidationView: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("交叉验证")
                    .font(.title2.weight(.semibold))
                Spacer()
                Button("返回对比页") {
                    model.backToComparison()
                }
                Button("回到当前模型") {
                    model.returnToSplit()
                }
            }

            Toggle("匿名（只显示回答 A/B/C，不写机器人名字）", isOn: $model.comparisonAnonymous)
                .onChange(of: model.comparisonAnonymous) { _ in
                    model.refreshCrossValidationPreview()
                }

            Picker("发给哪一个", selection: $model.crossValidationTarget) {
                ForEach(DesktopAppID.allCases) { app in
                    Text(app.displayName).tag(app)
                }
            }
            .pickerStyle(.segmented)
            .onChange(of: model.crossValidationTarget) { _ in
                model.refreshCrossValidationPreview()
            }

            Text("将发到该窗口当前打开的对话，不会强制新开对话。")
                .font(.caption)
                .foregroundStyle(.secondary)

            ScrollView {
                Text(model.crossValidationPreview)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .textSelection(.enabled)
            }
            .padding(8)
            .background(Color.secondary.opacity(0.06))
            .clipShape(RoundedRectangle(cornerRadius: 8))

            HStack {
                Button("发送交叉验证") {
                    model.sendCrossValidation()
                }
                .disabled(model.isBusy)
                Button("复制全文") {
                    ConversationBridge.copyToClipboard(model.crossValidationPreview)
                    model.banner = "交叉验证全文已复制到剪贴板，可手动粘贴。"
                }
            }
        }
        .padding(16)
        .onAppear {
            model.refreshCrossValidationPreview()
        }
    }
}
#endif
