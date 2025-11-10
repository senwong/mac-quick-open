import SwiftUI
import AppKit

/// 主窗口控制器
class MainWindowController: NSWindowController, NSWindowDelegate {
    static let shared = MainWindowController()
    
    private var dataManager: CursorDataManager?
    private var keyEventWindow: KeyEventWindow?
    
    private init() {
        // 创建自定义窗口（支持键盘事件）
        let window = KeyEventWindow(
            contentRect: NSRect(x: 0, y: 0, width: 600, height: 500),
            styleMask: [.titled, .closable, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        
        super.init(window: window)
        
        self.keyEventWindow = window
        
        window.titlebarAppearsTransparent = true
        window.titleVisibility = .hidden
        window.isMovableByWindowBackground = true
        window.level = .floating
        window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        window.animationBehavior = .documentWindow
        window.isReleasedWhenClosed = false
        window.delegate = self
        
        setupContent()
        setupKeyboardHandling()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    /// 设置窗口内容
    private func setupContent() {
        guard let window = window else { return }
        
        let dataManager = CursorDataManager()
        self.dataManager = dataManager
        
        let contentView = RecentFolderView(
            dataManager: dataManager,
            onSelect: { [weak self] folder in
                self?.handleFolderSelection(folder)
            },
            onClose: { [weak self] in
                self?.hideWindow()
            }
        )
        
        let hostingView = NSHostingView(rootView: contentView)
        
        // 创建键盘响应者视图作为容器
        let keyResponder = KeyResponderView(frame: NSRect(x: 0, y: 0, width: 600, height: 500))
        keyResponder.addSubview(hostingView)
        
        // 设置约束
        hostingView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            hostingView.topAnchor.constraint(equalTo: keyResponder.topAnchor),
            hostingView.bottomAnchor.constraint(equalTo: keyResponder.bottomAnchor),
            hostingView.leadingAnchor.constraint(equalTo: keyResponder.leadingAnchor),
            hostingView.trailingAnchor.constraint(equalTo: keyResponder.trailingAnchor)
        ])
        
        // 设置键盘事件处理
        keyResponder.onKeyDown = { [weak self] event in
            guard let self = self else { return false }
            return self.handleKeyboardEvent(event)
        }
        
        window.contentView = keyResponder
    }
    
    /// 处理键盘事件
    private func handleKeyboardEvent(_ event: NSEvent) -> Bool {
        print("🎹 键盘事件: keyCode=\(event.keyCode)")
        
        switch Int(event.keyCode) {
        case 126: // Up Arrow
            print("⬆️ 上箭头")
            NotificationCenter.default.post(name: .moveSelectionUp, object: nil)
            return true
            
        case 125: // Down Arrow
            print("⬇️ 下箭头")
            NotificationCenter.default.post(name: .moveSelectionDown, object: nil)
            return true
            
        case 36: // Return/Enter
            print("↵ 回车")
            NotificationCenter.default.post(name: .selectCurrentFolder, object: nil)
            return true
            
        case 53: // Escape
            print("⎋ Escape")
            hideWindow()
            return true
            
        default:
            return false
        }
    }
    
    /// 设置键盘处理
    private func setupKeyboardHandling() {
        // 键盘处理现在在 setupContent 中设置
    }
    
    /// 显示窗口
    func showWindow() {
        guard let window = window else { return }
        
        // 重新加载数据
        dataManager?.loadRecentFolders()
        
        // 居中显示
        window.center()
        
        // 强制激活应用（这很重要！）
        NSApp.activate(ignoringOtherApps: true)
        
        // 显示并激活窗口
        window.makeKeyAndOrderFront(nil)
        
        // 将自定义的 KeyResponderView 设为第一响应者
        if let responder = window.contentView {
            window.makeFirstResponder(responder)
            print("✅ 设置 KeyResponderView 为第一响应者")
        }
        
        // 额外确保机制
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            window.makeKey()
            if let responder = window.contentView {
                window.makeFirstResponder(responder)
            }
            print("✅ 窗口已完全激活 - 请按方向键测试")
        }
        
        print("✅ 窗口正在显示...")
    }
    
    /// 隐藏窗口
    func hideWindow() {
        window?.orderOut(nil)
        print("✅ 窗口已隐藏")
    }
    
    /// 切换窗口显示状态
    func toggleWindow() {
        if window?.isVisible == true {
            hideWindow()
        } else {
            showWindow()
        }
    }
    
    /// 处理文件夹选择
    private func handleFolderSelection(_ folder: RecentFolder) {
        print("📂 选择了文件夹: \(folder.path)")
        
        // 使用 Cursor 打开
        dataManager?.openWithCursor(folder)
        
        // 隐藏窗口
        hideWindow()
    }
    
    // MARK: - NSWindowDelegate
    
    func windowDidBecomeKey(_ notification: Notification) {
        print("🔑 窗口已成为关键窗口（Key Window）")
        // 再次确保 KeyResponderView 是第一响应者
        if let responder = window?.contentView {
            window?.makeFirstResponder(responder)
            print("🎯 重新设置第一响应者为 KeyResponderView")
        }
    }
    
    func windowDidResignKey(_ notification: Notification) {
        print("🔓 窗口失去焦点")
    }
}

// MARK: - Notifications

extension Notification.Name {
    static let moveSelectionUp = Notification.Name("moveSelectionUp")
    static let moveSelectionDown = Notification.Name("moveSelectionDown")
    static let selectCurrentFolder = Notification.Name("selectCurrentFolder")
}

