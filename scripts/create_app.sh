#!/bin/bash

# 创建 macOS .app 应用包

set -e

# 切换到项目根目录
cd "$(dirname "$0")/.." || exit 1

APP_NAME="MacQuickOpen"
VERSION="1.0.1"

echo "📦 开始创建 ${APP_NAME}.app..."
echo ""

# 1. 先构建 Release 版本
echo "🔨 构建 Release 版本..."
swift build -c release

# 2. 创建 .app 目录结构
echo "📁 创建应用包结构..."
APP_DIR="${APP_NAME}.app"
rm -rf "$APP_DIR"

mkdir -p "$APP_DIR/Contents/MacOS"
mkdir -p "$APP_DIR/Contents/Resources"

# 3. 复制可执行文件
echo "📋 复制可执行文件..."
cp .build/release/MacQuickOpen "$APP_DIR/Contents/MacOS/"
chmod +x "$APP_DIR/Contents/MacOS/MacQuickOpen"

# 4. 创建 Info.plist
echo "📝 创建 Info.plist..."
cat > "$APP_DIR/Contents/Info.plist" << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>zh_CN</string>
    <key>CFBundleExecutable</key>
    <string>MacQuickOpen</string>
    <key>CFBundleIdentifier</key>
    <string>com.wangshaosen.mac-quick-open</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>Mac Quick Open</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0.1</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>LSMinimumSystemVersion</key>
    <string>12.0</string>
    <key>LSUIElement</key>
    <false/>
    <key>NSHumanReadableCopyright</key>
    <string>Copyright © 2025 Wang Shaosen. All rights reserved.</string>
    <key>NSAppleEventsUsageDescription</key>
    <string>需要访问 Cursor 数据以显示最近打开的项目</string>
    <key>LSBackgroundOnly</key>
    <false/>
</dict>
</plist>
EOF

# 5. 创建图标（可选，这里使用系统默认）
# 如果有自定义图标，可以添加：
# cp Icon.icns "$APP_DIR/Contents/Resources/AppIcon.icns"

# 6. 代码签名（临时签名）
echo "✍️  进行临时代码签名..."
codesign --force --deep --sign - "$APP_DIR" 2>/dev/null || echo "⚠️  签名失败（可选）"

echo ""
echo "✅ 应用包创建成功！"
echo ""
echo "📍 位置: $(pwd)/${APP_DIR}"
echo "📊 大小: $(du -sh "$APP_DIR" | cut -f1)"
echo ""
echo "🚀 使用方法："
echo "   双击运行:  open ${APP_DIR}"
echo "   安装到应用程序:  cp -r ${APP_DIR} /Applications/"
echo ""

