#!/bin/bash

# Mac Quick Open 运行脚本

set -e

# 切换到项目根目录
cd "$(dirname "$0")/.." || exit 1

# 检查是否已构建 .app
if [ ! -d "MacQuickOpen.app" ]; then
    echo "⚠️  应用未构建，开始构建..."
    echo ""
    ./scripts/build.sh
fi

echo "🚀 启动 Mac Quick Open..."
echo ""
echo "💡 提示："
echo "   - 应用会在后台运行"
echo "   - 菜单栏会显示图标 📁"
echo "   - 按 Command+Shift+O 打开窗口"
echo "   - 使用方向键选择，回车打开项目"
echo ""

# 使用 open 命令启动应用（正确的 macOS 启动方式）
open MacQuickOpen.app

echo "✅ 应用已启动"
echo ""
echo "🔍 查看日志:"
echo "   log stream --predicate 'process == \"MacQuickOpen\"' --level debug"
echo ""

