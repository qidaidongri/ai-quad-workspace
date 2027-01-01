#if os(macOS)
import SwiftUI
import AIQuadCore

struct PermissionBanner: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(AccessibilityNotice.unauthorizedTitle)
                .font(.headline)
            Text(AccessibilityNotice.unauthorizedMessage)
                .font(.callout)
                .fixedSize(horizontal: false, vertical: true)
            VStack(alignment: .leading, spacing: 6) {
                Button(AccessibilityNotice.requestButton) {
                    model.requestAccessibilityPermission()
                }
                Button(AccessibilityNotice.revealButton) {
                    model.revealAppInFinder()
                }
                Button(AccessibilityNotice.recheckButton) {
                    model.recheckPermissionAfterSettings()
                }
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.red.opacity(0.12))
    }
}
#endif
