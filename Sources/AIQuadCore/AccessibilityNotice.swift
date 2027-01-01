import Foundation

public enum AccessibilityNotice: Sendable {
    public static let unauthorizedTitle = "需要辅助功能权限"

    public static let unauthorizedMessage = """
    KentBuddy 要用辅助功能读取并对齐 Gemini、ChatGPT、Grok Bot 的真实窗口。\
    当前尚未授权，窗口对齐、自动填字和读取回复都不会执行。\
    请打开「系统设置 → 隐私与安全性 → 辅助功能」，点 + 选择 KentBuddy.app，或打开 KentBuddy 的开关。\
    授权后点「重新检查权限」。若系统仍显示未授权，请完全退出并重新打开 KentBuddy。
    """

    public static let recheckButton = "重新检查权限"
    public static let openSettingsButton = "打开辅助功能设置"
}
