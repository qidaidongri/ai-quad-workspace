import Foundation

public enum WorkspaceViewMode: String, Equatable, Sendable {
    case split
    case comparison
    case crossValidation
}

public enum WorkspaceTab: Equatable, Hashable, Sendable {
    case desktop(DesktopAppID)
    case comparison

    public var title: String {
        switch self {
        case .desktop(let app):
            return app.displayName
        case .comparison:
            return "并排对比"
        }
    }
}

public struct WorkspaceSession: Equatable, Sendable {
    public var mode: WorkspaceViewMode
    public var activeTab: WorkspaceTab
    public var focusedApp: DesktopAppID
    public var lastError: String?

    public init(
        mode: WorkspaceViewMode = .split,
        activeTab: WorkspaceTab = .desktop(.gemini),
        focusedApp: DesktopAppID = .gemini,
        lastError: String? = nil
    ) {
        self.mode = mode
        self.activeTab = activeTab
        self.focusedApp = focusedApp
        self.lastError = lastError
    }

    public var selectedTab: DesktopAppID {
        focusedApp
    }
}

public enum WorkspaceEvent: Equatable, Sendable {
    case selectDesktopTab(DesktopAppID)
    case selectComparisonTab
    case requestComparison(hasReadableReply: Bool)
    case requestReturnToSplit
    case requestCrossValidation
    case requestBackToComparison
    case highlightReplyColumn(DesktopAppID)
}

/// 左侧控制台、右侧单窗口、并排对比和交叉验证之间的状态切换。
public enum WorkspaceReducer: Sendable {
    public static func reduce(_ session: WorkspaceSession, event: WorkspaceEvent) -> WorkspaceSession {
        var next = session
        next.lastError = nil

        switch event {
        case .selectDesktopTab(let app):
            next.mode = .split
            next.activeTab = .desktop(app)
            next.focusedApp = app

        case .selectComparisonTab:
            next.mode = .comparison
            next.activeTab = .comparison

        case .requestComparison:
            next.mode = .comparison
            next.activeTab = .comparison

        case .requestReturnToSplit:
            next.mode = .split
            next.activeTab = .desktop(session.focusedApp)

        case .requestCrossValidation:
            if session.mode == .comparison || session.mode == .crossValidation {
                next.mode = .crossValidation
                next.activeTab = .comparison
            } else {
                next.lastError = "请先进入并排对比，再做交叉验证。"
            }

        case .requestBackToComparison:
            if session.mode == .crossValidation || session.mode == .comparison {
                next.mode = .comparison
                next.activeTab = .comparison
            } else {
                next.lastError = "当前页面不能执行该操作。"
            }

        case .highlightReplyColumn(let app):
            next.focusedApp = app
        }

        return next
    }
}
