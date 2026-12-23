#!/usr/bin/env bash
# 自动化部署脚本：拉取代码 -> 构建镜像 -> 重启容器
set -euo pipefail

# 可通过环境变量覆盖默认值
IMAGE_NAME="${IMAGE_NAME:-django-demo:latest}"
CONTAINER_NAME="${CONTAINER_NAME:-django-demo}"
PORT="${PORT:-8000}"
BRANCH="${BRANCH:-main}"
DJANGO_SECRET_KEY="${DJANGO_SECRET_KEY:-django-insecure-change-me-in-production}"

# 始终在脚本所在目录（项目根目录）执行，避免相对路径出错
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

echo "==> [1/3] 拉取远端最新代码 (origin/${BRANCH})"
git fetch origin "$BRANCH"
git reset --hard "origin/${BRANCH}"

echo "==> [2/3] 构建镜像 ${IMAGE_NAME}"
docker build -t "$IMAGE_NAME" .

echo "==> [3/3] 重启容器 ${CONTAINER_NAME}"
docker stop "$CONTAINER_NAME" >/dev/null 2>&1 || true
docker rm "$CONTAINER_NAME" >/dev/null 2>&1 || true
docker run -d \
  --name "$CONTAINER_NAME" \
  --restart unless-stopped \
  -p "${PORT}:8000" \
  -e DJANGO_SECRET_KEY="$DJANGO_SECRET_KEY" \
  "$IMAGE_NAME"

echo "==> 部署完成：http://127.0.0.1:${PORT}/"
echo "==> 查看日志：docker logs -f ${CONTAINER_NAME}"
