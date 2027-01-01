import Foundation

public enum AccessibilityNotice: Sendable {
    public static let unauthorizedTitle = "需要辅助功能权限"

    public static let unauthorizedMessage = """
    KentBuddy 要用辅助功能读取并对齐 Gemini、ChatGPT、Grok Bot 的真实窗口。\
    当前尚未授权，窗口对齐、自动填字和读取回复都不会执行。\
    请确认系统设置标题是「辅助功能」，不是「系统与 App 保护覆盖」。\
    把 KentBuddy.app 拖入列表，或点 + 添加，并打开开关。\
    授权后点「重新检查权限」。若系统仍显示未授权，请完全退出并重新打开 KentBuddy。
    """

    public static let requestButton = "请求辅助功能授权"
    public static let revealButton = "在访达中显示 KentBuddy"
    public static let recheckButton = "重新检查权限"
}
