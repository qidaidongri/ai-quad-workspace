#if os(macOS)
import SwiftUI
import AIQuadCore

struct WorkspaceTabBar: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        HStack(spacing: 8) {
            ForEach(DesktopAppID.allCases) { app in
                tabButton(
                    title: app.displayName,
                    selected: model.session.activeTab == .desktop(app)
                ) {
                    model.selectDesktopTab(app)
                }
            }
            tabButton(
                title: "并排对比",
                selected: model.session.activeTab == .comparison
            ) {
                model.selectComparisonTab()
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(Color.secondary.opacity(0.08))
    }

    private func tabButton(title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(title, action: action)
            .buttonStyle(.borderedProminent)
            .tint(selected ? .accentColor : .gray)
    }
}
#endif
