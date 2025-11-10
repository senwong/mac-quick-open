#!/bin/bash

# Mac Quick Open 构建脚本

set -e

echo "🔨 开始构建 Mac Quick Open..."
echo ""

# 1. 清理旧的构建
if [ -d ".build" ]; then
    echo "🧹 清理旧的构建文件..."
    rm -rf .build
fi

# 2. 构建 Release 版本
echo "📦 构建 Release 版本..."
swift build -c release

if [ $? -ne 0 ]; then
    echo "❌ 构建失败"
    exit 1
fi

echo "✅ 构建成功!"
echo ""

# 3. 创建 .app 应用包
echo "📦 创建应用包..."
"$(dirname "$0")/create_app.sh"

echo ""
echo "🎉 构建完成！"
echo ""
echo "📍 应用位置: MacQuickOpen.app"
echo ""
echo "🚀 运行应用:"
echo "   ./scripts/run.sh"
echo "   或者: open MacQuickOpen.app"
echo ""
echo "📦 安装到系统:"
echo "   cp -r MacQuickOpen.app /Applications/"
echo ""

