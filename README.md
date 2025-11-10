# Mac Quick Open for Cursor

一个轻量级的 macOS 应用，用于快速打开 Cursor 最近访问的项目文件夹。

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![macOS](https://img.shields.io/badge/macOS-12.0+-blue.svg)](https://www.apple.com/macos/)
[![Swift](https://img.shields.io/badge/Swift-5.9-orange.svg)](https://swift.org/)

## ✨ 功能特性

- 🚀 **全局快捷键**: 使用 `Command + Shift + O` 快速唤起应用
- 📁 **智能列表**: 自动读取 Cursor 最近打开的文件夹列表
- 🔍 **实时搜索**: 支持搜索过滤项目名称和路径
- ⌨️ **键盘导航**: 支持上下方向键选择，回车键打开
- 🎯 **快速启动**: 直接使用 Cursor 打开选中的文件夹
- 🖥️ **原生体验**: 基于 Swift 和 SwiftUI 构建的原生 macOS 应用

## 📋 系统要求

- macOS 12.0 (Monterey) 或更高版本
- 已安装 Cursor 编辑器

## 🚀 快速开始

### 安装

```bash
# 1. 克隆项目
git clone https://github.com/your-username/mac-quick-open.git
cd mac-quick-open

# 2. 构建
./scripts/build.sh

# 3. 运行
./scripts/run.sh
```

### 首次使用

1. **授予辅助功能权限**（必须）：
   - 系统偏好设置 → 安全性与隐私 → 隐私 → 辅助功能
   - 添加并勾选 `MacQuickOpen`

2. **测试快捷键**：
   - 按 `Command + Shift + O`
   - 窗口应该立即出现

## 💡 使用方法

### 快捷键

| 功能 | 按键 |
|------|------|
| 打开窗口 | `Command + Shift + O` |
| 向上选择 | `↑` |
| 向下选择 | `↓` |
| 打开项目 | `Enter` |
| 关闭窗口 | `Esc` |
| 搜索 | 直接输入文字 |

### 搜索功能

- 在搜索框中输入关键词过滤项目
- 支持搜索项目名称和路径
- 点击 × 清除搜索

## 🔧 构建和开发

### 构建命令

```bash
# 完整构建（创建 .app）
./scripts/build.sh

# 仅编译
swift build -c release

# 创建 DMG 安装包
./scripts/create_dmg.sh
```

### 项目结构

```
mac-quick-open/
├── Sources/MacQuickOpen/
│   ├── App/                   # 应用入口
│   ├── Managers/              # 管理类
│   ├── Views/                 # UI 视图
│   └── Models/                # 数据模型
├── scripts/                   # 脚本文件
│   ├── build.sh              # 构建脚本
│   ├── run.sh                # 运行脚本
│   ├── create_app.sh         # 创建 .app
│   ├── create_dmg.sh         # 创建 DMG
│   ├── test_cursor_db.sh     # 测试脚本
│   └── info.sh               # 信息脚本
└── MacQuickOpen.app/          # 应用包（构建后）
```

### 技术栈

- **语言**: Swift 5.9
- **UI**: SwiftUI
- **构建**: Swift Package Manager
- **数据**: SQLite3

## 📦 安装到系统

```bash
# 复制到应用程序文件夹
cp -r MacQuickOpen.app /Applications/

# 运行
open /Applications/MacQuickOpen.app
```

### 设置开机自启

1. 系统偏好设置 → 用户与群组 → 登录项
2. 点击 + 添加 `MacQuickOpen.app`
3. 勾选"隐藏"（可选）

## 🐛 故障排除

### 快捷键不工作

**问题**: 按 `Command+Shift+O` 没反应

**解决**:
1. 检查辅助功能权限是否已授予
2. 检查是否有其他应用占用该快捷键
3. 重启应用

### 窗口显示空列表

**问题**: 打开窗口后显示"暂无最近打开的项目"

**解决**:
1. 在 Cursor 中打开一些项目
2. 运行测试脚本验证数据：
   ```bash
   ./scripts/test_cursor_db.sh
   ```

### 方向键不响应

**问题**: 按方向键后选择不移动

**原因**: 可能从终端直接运行了可执行文件

**解决**:
```bash
# ❌ 不要这样
./.build/release/MacQuickOpen

# ✅ 正确方式
./scripts/run.sh
# 或
open MacQuickOpen.app
```

### 无法打开项目

**问题**: 选择项目后没有反应

**解决**:
1. 确认 Cursor 已安装：
   ```bash
   ls /Applications/Cursor.app
   ```
2. 安装 Cursor 命令行工具：
   - 打开 Cursor
   - Command Palette → `Shell Command: Install 'cursor' command in PATH`

## 📚 数据来源

应用从以下位置读取 Cursor 的历史记录：

```
~/Library/Application Support/Cursor/User/globalStorage/state.vscdb
```

通过 SQL 查询获取：

```sql
SELECT value FROM ItemTable WHERE key = 'history.recentlyOpenedPathsList'
```

## 🤝 贡献

欢迎提交 Issue 和 Pull Request！

## 📄 许可证

MIT License - 详见 [LICENSE](LICENSE) 文件

## 👤 作者

Wang Shaosen

## 🔗 相关链接

- [Cursor 编辑器](https://cursor.sh/)
- [Swift 官网](https://swift.org/)

---

**享受高效的工作流程！** 🚀
