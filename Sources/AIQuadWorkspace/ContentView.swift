#if os(macOS)
import SwiftUI
import AIQuadCore

struct ContentView: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        VStack(spacing: 0) {
            if !model.accessibilityTrusted {
                PermissionBanner()
            }

            if !model.banner.isEmpty {
                Text(model.banner)
                    .font(.callout)
                    .foregroundStyle(.primary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(10)
                    .background(Color.orange.opacity(0.12))
            }

            Group {
                switch model.session.mode {
                case .quad:
                    QuadControlView()
                case .comparison:
                    ComparisonView()
                case .crossValidation:
                    CrossValidationView()
                }
            }
        }
        .onAppear {
            model.bootstrap()
        }
    }
}
#endif
