#!/bin/bash

# Mac Quick Open 信息脚本

clear
echo "╔═══════════════════════════════════════════════════════════╗"
echo "║                                                           ║"
echo "║            🚀 Mac Quick Open for Cursor 🚀               ║"
echo "║                                                           ║"
echo "╚═══════════════════════════════════════════════════════════╝"
echo ""

echo "📦 项目信息"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  名称: Mac Quick Open"
echo "  版本: 1.0.0"
echo "  作者: Wang Shaosen"
echo "  协议: MIT License"
echo "  创建: 2025-11-07"
echo ""

echo "🎯 功能特点"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  ✅ 全局快捷键 Command+Shift+O"
echo "  ✅ 显示 Cursor 最近打开的项目"
echo "  ✅ 键盘快速导航"
echo "  ✅ 一键打开项目"
echo "  ✅ 菜单栏常驻"
echo ""

# 检查构建状态
if [ -f ".build/release/MacQuickOpen" ]; then
    SIZE=$(ls -lh .build/release/MacQuickOpen | awk '{print $5}')
    echo "✅ 应用已构建"
    echo "   大小: $SIZE"
else
    echo "⚠️  应用未构建，请先运行: ./build.sh"
fi
echo ""

# 检查数据库
DB_PATH="$HOME/Library/Application Support/Cursor/User/globalStorage/state.vscdb"
if [ -f "$DB_PATH" ]; then
    DB_SIZE=$(ls -lh "$DB_PATH" | awk '{print $5}')
    echo "✅ Cursor 数据库已找到"
    echo "   大小: $DB_SIZE"
    
    # 统计记录数
    if command -v sqlite3 &> /dev/null; then
        COUNT=$(sqlite3 "$DB_PATH" "SELECT COUNT(*) FROM ItemTable" 2>/dev/null || echo "0")
        echo "   记录: $COUNT 条"
    fi
else
    echo "⚠️  Cursor 数据库未找到"
    echo "   请确保 Cursor 已安装并至少打开过一次"
fi
echo ""

echo "🚀 快速命令"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  构建应用:    ./scripts/build.sh              (创建 .app)"
echo "  运行应用:    ./scripts/run.sh 或 open MacQuickOpen.app"
echo "  创建 DMG:    ./scripts/create_dmg.sh"
echo "  测试数据库:  ./scripts/test_cursor_db.sh"
echo "  查看信息:    ./scripts/info.sh"
echo ""

echo "📚 文档"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  项目文档:    cat README.md"
echo "  更新日志:    cat CHANGELOG.md"
echo ""

echo "⌨️  使用方法"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  打开窗口:    Command + Shift + O"
echo "  上下选择:    ↑ / ↓"
echo "  打开项目:    Enter"
echo "  关闭窗口:    Esc"
echo ""

echo "💡 提示: 第一次运行需要授予辅助功能权限"
echo "   系统偏好设置 → 安全性与隐私 → 隐私 → 辅助功能"
echo ""

