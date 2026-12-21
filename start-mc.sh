#!/usr/bin/env bash
# Khởi động Pumpkin server (dùng cho Codespaces / máy local).
# Pumpkin đọc pumpkin.toml và thế giới world/ ở thư mục này. Không cần Java, không cần EULA.
set -e
cd "$(dirname "$0")"

if [ ! -x "$HOME/bin/pumpkin" ]; then
  bash .devcontainer/setup.sh
fi

exec "$HOME/bin/pumpkin"
