import Foundation

public enum AccessibilityNotice: Sendable {
    public static let unauthorizedTitle = "需要授权"

    public static let unauthorizedMessage = """
    KentBuddy 要读取并对齐 Gemini、ChatGPT、Grok Bot 的真实窗口。\
    当前尚未授权，窗口对齐、自动填字和读取回复都不会执行。\
    请打开「系统设置 → 隐私与安全性 → 系统与 App 保护覆盖」。\
    如果列表里没有 KentBuddy，点左下角「+」，选择 KentBuddy.app，再打开它的开关。\
    授权后完全退出并重新打开 KentBuddy。
    """

    public static let requestButton = "请求授权"
    public static let revealButton = "在访达中显示 KentBuddy"
    public static let recheckButton = "重新检查权限"
}
