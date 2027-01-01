import Foundation
import AIQuadCore

struct AppRuntimeStatus: Equatable {
    var app: DesktopAppID
    var installed: Bool = false
    var running: Bool = false
    var aligned: Bool = false
    var lastReadCount: Int = 0
    var lastWindowText: String = ""
    var lastReply: ReplyCapture = .unreadable(reason: "尚未读取")
    var lastAction: String = "尚未操作"
    var needsManualFallback: Bool = false
}
