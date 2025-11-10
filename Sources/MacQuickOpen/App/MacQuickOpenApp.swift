import SwiftUI

/// 应用入口
@main
struct MacQuickOpenApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        // 使用 Settings 以避免创建默认窗口
        Settings {
            EmptyView()
        }
    }
}

