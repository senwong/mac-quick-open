import AppKit
import SwiftUI

/// 应用程序委托
class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem?
    private var mainWindowController: MainWindowController?
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        print("🚀 Mac Quick Open 启动成功")
        
        // 检查辅助功能权限
        _ = HotkeyManager.checkAccessibilityPermission()
        
        // 设置状态栏图标
        setupStatusBar()
        
        // 初始化主窗口控制器
        mainWindowController = MainWindowController.shared
        
        // 注册全局快捷键 Command+Shift+O
        HotkeyManager.shared.register { [weak self] in
            print("🎯 快捷键触发: Command+Shift+O")
            self?.mainWindowController?.toggleWindow()
        }
    }
    
    func applicationWillTerminate(_ notification: Notification) {
        // 注销快捷键
        HotkeyManager.shared.unregister()
        print("👋 Mac Quick Open 已退出")
    }
    
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        // 点击 Dock 图标时显示窗口
        if !flag {
            mainWindowController?.showWindow()
        }
        return true
    }
    
    /// 设置状态栏图标和菜单
    private func setupStatusBar() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        
        if let button = statusItem?.button {
            button.image = NSImage(systemSymbolName: "folder.badge.gearshape", accessibilityDescription: "Mac Quick Open")
            button.image?.isTemplate = true
        }
        
        // 创建菜单
        let menu = NSMenu()
        
        menu.addItem(NSMenuItem(
            title: "显示窗口 (⌘⇧O)",
            action: #selector(showWindow),
            keyEquivalent: ""
        ))
        
        menu.addItem(NSMenuItem.separator())
        
        menu.addItem(NSMenuItem(
            title: "关于 Mac Quick Open",
            action: #selector(showAbout),
            keyEquivalent: ""
        ))
        
        menu.addItem(NSMenuItem.separator())
        
        menu.addItem(NSMenuItem(
            title: "退出",
            action: #selector(NSApplication.terminate(_:)),
            keyEquivalent: "q"
        ))
        
        statusItem?.menu = menu
    }
    
    @objc private func showWindow() {
        mainWindowController?.showWindow()
    }
    
    @objc private func showAbout() {
        NSApp.orderFrontStandardAboutPanel(options: [
            .applicationName: "Mac Quick Open",
            .applicationVersion: "1.0.0",
            .credits: NSAttributedString(string: "快速打开 Cursor 最近项目的工具"),
        ])
    }
}

