import AppKit

/// 自定义窗口类，直接处理键盘事件
class KeyEventWindow: NSWindow {
    var onKeyDown: ((NSEvent) -> Bool)?
    
    override func keyDown(with event: NSEvent) {
        // 先让自定义处理器处理
        if let handler = onKeyDown, handler(event) {
            // 如果处理器返回 true，表示已处理，不再传递
            return
        }
        // 否则调用默认处理
        super.keyDown(with: event)
    }
    
    override var canBecomeKey: Bool {
        return true
    }
    
    override var canBecomeMain: Bool {
        return true
    }
    
    override var acceptsFirstResponder: Bool {
        return true
    }
}

