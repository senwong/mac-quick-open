# 更新日志

## v1.0.1 (2025-11-07)

### 🐛 Bug 修复

- **修复键盘焦点问题**: 解决了打开窗口后上下方向键不起作用的问题
  - 窗口现在会正确获取键盘焦点
  - 添加了延迟确保机制，确保焦点正确切换
  - 使用 NotificationCenter 改进键盘事件传递
  - 添加了 NSWindowDelegate 来监控窗口状态

### 🔧 技术改进

- 重构了键盘事件处理逻辑
- 在 MainWindowController 中集中管理键盘事件
- 通过通知机制在窗口和视图之间传递事件
- 添加了事件监听器的正确清理

### 📝 修改的文件

- `Sources/MacQuickOpen/Views/MainWindow.swift`
  - 添加了 `NSWindowDelegate` 协议
  - 添加了 `setupKeyboardMonitoring()` 方法
  - 改进了 `showWindow()` 方法的焦点获取逻辑
  - 添加了 `windowDidBecomeKey` 委托方法
  
- `Sources/MacQuickOpen/Views/RecentFolderView.swift`
  - 移除了局部的键盘事件处理
  - 使用 `onReceive` 监听通知
  - 简化了视图逻辑

### 🚀 使用说明

如果之前遇到键盘不响应的问题，请：

1. 重新构建应用：
   ```bash
   ./build.sh
   ```

2. 运行应用：
   ```bash
   ./run.sh
   ```

3. 测试：
   - 按 `Command+Shift+O` 打开窗口
   - 使用上下方向键应该可以正常选择
   - 按回车打开选中的文件夹
   - 按 Esc 关闭窗口

### 💡 预期行为

现在当你按 `Command+Shift+O` 时：
- 窗口会立即出现在屏幕中央
- 应用会自动获取焦点（前置到最前）
- 控制台会显示 "✅ 窗口已显示并获取焦点"
- 稍后会显示 "✅ 窗口已获取焦点"（确认焦点切换成功）
- 上下方向键立即可用，无需点击窗口

---

## v1.0.0 (2025-11-07)

### ✨ 首次发布

- 全局快捷键 Command+Shift+O
- 读取 Cursor 历史记录
- 美观的 SwiftUI 界面
- 键盘导航支持
- 菜单栏图标
- 自动过滤无效路径

