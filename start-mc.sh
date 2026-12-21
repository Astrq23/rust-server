#!/usr/bin/env bash
# Chạy Pumpkin server. Thế giới, config, log... nằm trong thư mục server/.
set -euo pipefail

cd "$(dirname "$0")"

if [ ! -x "$HOME/bin/pumpkin" ]; then
  echo ">> Chưa có ~/bin/pumpkin, đang cài..."
  bash .devcontainer/setup.sh
fi

mkdir -p server
cd server
exec "$HOME/bin/pumpkin"
