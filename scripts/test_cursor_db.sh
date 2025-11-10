#!/bin/bash

# 测试 Cursor 数据库访问脚本

echo "🔍 检查 Cursor 数据库..."
echo ""

DB_PATH="$HOME/Library/Application Support/Cursor/User/globalStorage/state.vscdb"

# 检查数据库文件是否存在
if [ ! -f "$DB_PATH" ]; then
    echo "❌ Cursor 数据库文件不存在"
    echo "   路径: $DB_PATH"
    echo ""
    echo "   请确保："
    echo "   1. Cursor 已安装"
    echo "   2. 至少在 Cursor 中打开过一个项目"
    exit 1
fi

echo "✅ 数据库文件存在"
echo "   路径: $DB_PATH"
echo "   大小: $(ls -lh "$DB_PATH" | awk '{print $5}')"
echo ""

# 检查是否安装了 sqlite3
if ! command -v sqlite3 &> /dev/null; then
    echo "❌ sqlite3 命令未找到"
    exit 1
fi

echo "🔍 查询历史记录..."
echo ""

# 查询历史记录
RESULT=$(sqlite3 "$DB_PATH" "SELECT value FROM ItemTable WHERE key = 'history.recentlyOpenedPathsList'" 2>&1)

if [ $? -ne 0 ]; then
    echo "❌ 查询失败: $RESULT"
    exit 1
fi

if [ -z "$RESULT" ]; then
    echo "⚠️  历史记录为空"
    echo "   请在 Cursor 中打开一些项目后再试"
    exit 0
fi

echo "✅ 成功获取历史记录"
echo ""

# 尝试解析 JSON（如果安装了 jq）
if command -v jq &> /dev/null; then
    echo "📂 最近打开的文件夹："
    echo ""
    
    FOLDERS=$(echo "$RESULT" | jq -r '.entries[] | select(.folderUri != null) | .folderUri' 2>/dev/null | head -10)
    
    if [ ! -z "$FOLDERS" ]; then
        echo "$FOLDERS" | while IFS= read -r uri; do
            # 移除 file:// 前缀
            path="${uri#file://}"
            # URL 解码
            path=$(printf '%b' "${path//%/\\x}")
            # 检查路径是否存在
            if [ -d "$path" ]; then
                echo "   ✅ $path"
            else
                echo "   ❌ $path (不存在)"
            fi
        done
    else
        echo "   (未找到文件夹路径)"
    fi
    echo ""
else
    echo "💡 提示: 安装 jq 可以查看详细信息"
    echo "   brew install jq"
    echo ""
fi

# 统计数量
if command -v jq &> /dev/null; then
    COUNT=$(echo "$RESULT" | jq '.entries | length' 2>/dev/null)
    echo "📊 总共找到 $COUNT 条历史记录"
else
    echo "📊 数据库查询成功"
fi

echo ""
echo "✅ 测试完成！Mac Quick Open 应该可以正常工作。"

