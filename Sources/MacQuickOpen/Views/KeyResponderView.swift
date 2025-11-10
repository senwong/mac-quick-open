import AppKit

/// 自定义视图，专门用于接收键盘事件
class KeyResponderView: NSView {
    var onKeyDown: ((NSEvent) -> Bool)?
    
    override var acceptsFirstResponder: Bool {
        return true
    }
    
    override func becomeFirstResponder() -> Bool {
        print("🎯 KeyResponderView 成为第一响应者")
        return true
    }
    
    override func keyDown(with event: NSEvent) {
        print("🎹 KeyResponderView 收到键盘事件: keyCode=\(event.keyCode)")
        
        // 让自定义处理器处理
        if let handler = onKeyDown, handler(event) {
            // 如果处理器返回 true，表示已处理
            return
        }
        
        // 否则调用默认处理
        super.keyDown(with: event)
    }
    
    override func performKeyEquivalent(with event: NSEvent) -> Bool {
        // 也处理快捷键
        if event.type == .keyDown {
            keyDown(with: event)
            return true
        }
        return super.performKeyEquivalent(with: event)
    }
}

