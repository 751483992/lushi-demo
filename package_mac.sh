#!/bin/bash

APP_NAME="HearthstoneDemo"
BUILD_DIR="build"
APP_DIR="${BUILD_DIR}/${APP_NAME}.app"
GODOT_APP_SRC="/Users/wzj/Downloads/Godot.app"

echo "🧹 正在清理旧的构建文件..."
rm -rf "${APP_DIR}" "${BUILD_DIR}/${APP_NAME}-macOS.zip"

echo "📂 正在克隆完整 Godot 引擎环境 (包含所有运行时库)..."
# 直接复制整个应用包
cp -R "${GODOT_APP_SRC}" "${APP_DIR}"

echo "⚙️ 正在重命名引擎二进制文件..."
# 移动原始二进制文件作为内部引擎
mv "${APP_DIR}/Contents/MacOS/Godot" "${APP_DIR}/Contents/MacOS/Godot-bin"

echo "📝 正在配置应用身份标识 (Info.plist)..."
# 修改应用名称和标识
sed -i '' "s/<string>Godot<\/string>/<string>${APP_NAME}<\/string>/g" "${APP_DIR}/Contents/Info.plist"
# 确保权限
chmod 644 "${APP_DIR}/Contents/Info.plist"

echo "📦 正在注入项目资源 (显示实时进度)..."
mkdir -p "${APP_DIR}/Contents/Resources/game_project"
rsync -a --info=progress2 --exclude 'build' \
         --exclude '.git' \
         --exclude '.godot' \
         --exclude 'export_presets.cfg' \
         --exclude '.DS_Store' \
         ./ "${APP_DIR}/Contents/Resources/game_project/"

echo "🚀 正在生成独立启动入口..."
cat << 'EOF' > "${APP_DIR}/Contents/MacOS/Godot"
#!/bin/sh
# 这是一个启动包装脚本，它会让内置引擎加载内部的项目文件夹
SCRIPT_DIR="$(CDPATH= cd -- "$(dirname "$0")" && pwd)"
APP_DIR="$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)"
PROJECT_DIR="$APP_DIR/Resources/game_project"
exec "$SCRIPT_DIR/Godot-bin" --path "$PROJECT_DIR" "$@"
EOF

chmod +x "${APP_DIR}/Contents/MacOS/Godot"

echo "🤐 正在进行最终全量压缩 (制作独立安装包)..."
cd "${BUILD_DIR}"
ditto -c -k --sequesterRsrc --keepParent "${APP_NAME}.app" "${APP_NAME}-macOS.zip"

echo "✅ 打包完成！"
echo "👉 输出文件位置: build/${APP_NAME}-macOS.zip"
echo "💡 提示：如果其他 Mac 用户下载后提示“应用已损坏无法打开”，请让他们在终端运行: xattr -cr ${APP_NAME}.app"
