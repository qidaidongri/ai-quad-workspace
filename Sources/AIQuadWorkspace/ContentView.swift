#if os(macOS)
import AppKit
import SwiftUI
import AIQuadCore

struct ContentView: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        VStack(spacing: 0) {
            WorkspaceTabBar()

            if !model.accessibilityTrusted {
                PermissionBanner()
            }

            if shouldShowBanner {
                Text(model.banner)
                    .font(.callout)
                    .foregroundStyle(.primary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(10)
                    .background(Color.orange.opacity(0.12))
            }

            Group {
                switch model.session.mode {
                case .split:
                    QuadControlView()
                case .comparison:
                    ComparisonView()
                case .crossValidation:
                    CrossValidationView()
                }
            }
        }
        .onAppear {
            AppActivation.becomeForegroundApp()
            model.bootstrap()
        }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            model.recheckPermissionAfterSettings()
        }
    }

    private var shouldShowBanner: Bool {
        let text = model.banner.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return false }
        if !model.accessibilityTrusted && text == AccessibilityNotice.unauthorizedMessage {
            return false
        }
        return true
    }
}
#endif
