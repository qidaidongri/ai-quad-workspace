import Foundation

public enum ChatGPTDraftNotice: Sendable {
    public static let unread = "未读到 ChatGPT 输入框内容，可先在 ChatGPT 里全选复制/剪切后点『从剪贴板粘贴』"
    public static let emptyClipboard = "剪贴板里没有可粘贴的文字。"
}
