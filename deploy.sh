#!/usr/bin/env bash
# 服务器一键部署：从 GitHub 拉取代码 -> 自动构建镜像 -> 启动容器
# 用法：bash deploy.sh（默认部署到 ~/xj，可用 APP_DIR=/other/path 覆盖）
# 无 SSH Key 的服务器可用 HTTPS：REPO_URL=https://github.com/cxzhouyq/xj.git bash deploy.sh
set -euo pipefail

REPO_URL="${REPO_URL:-git@github.com:cxzhouyq/xj.git}"
BRANCH="${BRANCH:-main}"
APP_DIR="${APP_DIR:-$HOME/xj}"

if [ ! -d "$APP_DIR/.git" ]; then
  mkdir -p "$(dirname "$APP_DIR")"
  git clone -b "$BRANCH" "$REPO_URL" "$APP_DIR"
else
  # 只接受快进合并；如服务器上有本地改动会直接报错，避免覆盖
  git -C "$APP_DIR" pull --ff-only origin "$BRANCH"
fi

cd "$APP_DIR"

if docker compose version >/dev/null 2>&1; then
  COMPOSE="docker compose"
else
  COMPOSE="docker-compose"
fi

$COMPOSE up -d --build
$COMPOSE logs --tail=50
