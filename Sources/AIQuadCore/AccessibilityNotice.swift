import Foundation

public enum AccessibilityNotice: Sendable {
    public static let unauthorizedTitle = "需要辅助功能权限"

    public static let unauthorizedMessage = """
    本工具要用辅助功能读取并对齐 Gemini、ChatGPT、Grok Bot 的真实窗口。\
    当前尚未授权，窗口对齐、自动填字和读取回复都不会执行。\
    请打开「系统设置 → 隐私与安全性 → 辅助功能」，勾选本工具；\
    若通过终端启动，也请勾选该终端。授权后点「重新检查权限」。
    """

    public static let recheckButton = "重新检查权限"
    public static let openSettingsButton = "打开辅助功能设置"
}
