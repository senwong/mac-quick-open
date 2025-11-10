import AppKit
import Carbon

/// 管理全局快捷键
class HotkeyManager {
    static let shared = HotkeyManager()
    
    private var eventHandler: EventHandlerRef?
    private var hotKeyID = EventHotKeyID(signature: 0x4D514F, id: 1) // 'MQO' = Mac Quick Open
    private var hotKeyRef: EventHotKeyRef?
    private var onHotkey: (() -> Void)?
    
    private init() {}
    
    /// 注册全局快捷键 Command+Shift+O
    func register(onTrigger: @escaping () -> Void) {
        self.onHotkey = onTrigger
        
        // 设置快捷键: Command + Shift + O
        let keyCode: UInt32 = 31 // O 键的 keyCode
        let modifiers: UInt32 = UInt32(cmdKey | shiftKey)
        
        var eventType = EventTypeSpec(eventClass: OSType(kEventClassKeyboard),
                                     eventKind: UInt32(kEventHotKeyPressed))
        
        // 安装事件处理器
        InstallEventHandler(
            GetApplicationEventTarget(),
            { (handler, event, userData) -> OSStatus in
                // 从 userData 获取 HotkeyManager 实例
                let manager = Unmanaged<HotkeyManager>.fromOpaque(userData!).takeUnretainedValue()
                manager.onHotkey?()
                return noErr
            },
            1,
            &eventType,
            Unmanaged.passUnretained(self).toOpaque(),
            &eventHandler
        )
        
        // 注册快捷键
        let status = RegisterEventHotKey(
            keyCode,
            modifiers,
            hotKeyID,
            GetApplicationEventTarget(),
            0,
            &hotKeyRef
        )
        
        if status == noErr {
            print("✅ 全局快捷键注册成功: Command+Shift+O")
        } else {
            print("❌ 全局快捷键注册失败: \(status)")
        }
    }
    
    /// 注销快捷键
    func unregister() {
        if let hotKeyRef = hotKeyRef {
            UnregisterEventHotKey(hotKeyRef)
            self.hotKeyRef = nil
        }
        
        if let eventHandler = eventHandler {
            RemoveEventHandler(eventHandler)
            self.eventHandler = nil
        }
        
        print("✅ 全局快捷键已注销")
    }
    
    /// 检查是否有辅助功能权限
    static func checkAccessibilityPermission() -> Bool {
        let options = [kAXTrustedCheckOptionPrompt.takeRetainedValue() as String: true]
        let trusted = AXIsProcessTrustedWithOptions(options as CFDictionary)
        
        if !trusted {
            print("⚠️ 需要辅助功能权限才能使用全局快捷键")
        }
        
        return trusted
    }
}

