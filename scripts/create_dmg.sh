#!/bin/bash

# 创建可分发的 DMG 安装包

set -e

APP_NAME="MacQuickOpen"
DMG_NAME="MacQuickOpen-Installer"
VERSION="1.0.1"

echo "💿 开始创建 DMG 安装包..."
echo ""

# 切换到项目根目录
cd "$(dirname "$0")/.." || exit 1

# 1. 确保 .app 存在
if [ ! -d "${APP_NAME}.app" ]; then
    echo "⚠️  ${APP_NAME}.app 不存在，先创建应用包..."
    ./scripts/create_app.sh
fi

# 2. 创建临时目录
echo "📁 创建临时目录..."
TMP_DIR="dmg_temp"
rm -rf "$TMP_DIR"
mkdir -p "$TMP_DIR"

# 3. 复制应用到临时目录
echo "📋 复制应用..."
cp -r "${APP_NAME}.app" "$TMP_DIR/"

# 4. 创建应用程序文件夹的软链接
echo "🔗 创建 Applications 链接..."
ln -s /Applications "$TMP_DIR/Applications"

# 5. 添加 README
echo "📝 添加安装说明..."
cat > "$TMP_DIR/使用说明.txt" << 'EOF'
Mac Quick Open for Cursor - 安装说明

安装步骤：
1. 将 MacQuickOpen.app 拖到 Applications 文件夹
2. 打开 Applications 文件夹，双击运行 MacQuickOpen
3. 首次运行时授予辅助功能权限：
   系统偏好设置 → 安全性与隐私 → 隐私 → 辅助功能
   
使用方法：
- 按 Command+Shift+O 打开窗口
- 使用上下方向键选择项目
- 按回车打开选中的项目
- 按 Esc 关闭窗口

更多信息: https://github.com/yourusername/mac-quick-open
EOF

# 6. 创建 DMG
echo "💿 创建 DMG 镜像..."
DMG_FILE="${DMG_NAME}-v${VERSION}.dmg"
rm -f "$DMG_FILE"

# 使用 hdiutil 创建 DMG
hdiutil create -volname "${APP_NAME}" \
    -srcfolder "$TMP_DIR" \
    -ov -format UDZO \
    "$DMG_FILE"

# 7. 清理临时文件
echo "🧹 清理临时文件..."
rm -rf "$TMP_DIR"

echo ""
echo "✅ DMG 创建成功！"
echo ""
echo "📍 位置: $(pwd)/${DMG_FILE}"
echo "📊 大小: $(du -sh "$DMG_FILE" | cut -f1)"
echo ""
echo "🚀 使用方法："
echo "   打开 DMG:  open ${DMG_FILE}"
echo "   测试安装:  双击 DMG 后将应用拖到 Applications"
echo ""
echo "💡 提示："
echo "   - 用户打开 DMG 后，将应用拖到 Applications 文件夹即可安装"
echo "   - DMG 可以直接分发给其他用户"
echo ""

