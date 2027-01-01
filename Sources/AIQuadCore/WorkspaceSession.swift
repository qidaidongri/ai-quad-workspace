import Foundation

public enum WorkspaceViewMode: String, Equatable, Sendable {
    case quad
    case comparison
    case crossValidation
}

public struct WorkspaceSession: Equatable, Sendable {
    public var mode: WorkspaceViewMode
    public var selectedTab: DesktopAppID
    public var lastError: String?

    public init(
        mode: WorkspaceViewMode = .quad,
        selectedTab: DesktopAppID = .gemini,
        lastError: String? = nil
    ) {
        self.mode = mode
        self.selectedTab = selectedTab
        self.lastError = lastError
    }
}

public enum WorkspaceEvent: Equatable, Sendable {
    case requestComparison(hasReadableReply: Bool)
    case requestReturnToQuad
    case requestCrossValidation
    case requestBackToComparison
    case selectTab(DesktopAppID)
}

/// 四分区、对比页、交叉验证之间的状态切换。对比页是额外视图。
public enum WorkspaceReducer: Sendable {
    public static func reduce(_ session: WorkspaceSession, event: WorkspaceEvent) -> WorkspaceSession {
        var next = session
        next.lastError = nil

        switch (session.mode, event) {
        case (.quad, .requestComparison(let hasReadableReply)):
            if hasReadableReply {
                next.mode = .comparison
            } else {
                next.lastError = "还没有可对比的回复。请先发送并读取，或手动粘贴各窗口这一轮的回复。"
            }

        case (.comparison, .requestReturnToQuad),
             (.crossValidation, .requestReturnToQuad):
            next.mode = .quad

        case (.comparison, .requestCrossValidation):
            next.mode = .crossValidation

        case (.crossValidation, .requestBackToComparison):
            next.mode = .comparison

        case (_, .selectTab(let tab)):
            next.selectedTab = tab

        case (.quad, .requestReturnToQuad):
            break

        default:
            next.lastError = "当前页面不能执行该操作。"
        }

        return next
    }
}
