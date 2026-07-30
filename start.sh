#!/bin/bash
# SK视频 - Railway 启动脚本（简洁版）
set -e

echo "========================================="
echo "  SK视频后端 - Railway 启动"
echo "========================================="
echo "[配置] PORT: $PORT"

# 1. 用 Node.js 生成 config.yaml（避免 bash 转义问题）
node /app/generate-config.js

# 2. 后台初始化数据库（不阻塞启动）
echo "[数据库] 后台初始化数据库..."
node /app/init-db.js &

# 3. 通过 wrapper 启动（先响应健康检查，再启动真实服务）
echo "[启动] 启动 wrapper..."
exec node /app/wrapper.js