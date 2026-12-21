#!/usr/bin/env bash
# Một lệnh: bật playit (nền) + bật Pumpkin server (foreground).
set -e
cd "$(dirname "$0")"

PUMPKIN_BIN="$HOME/bin/pumpkin"
PLAYIT_BIN="$HOME/bin/playit"
PLAYIT_CFG="$HOME/.config/playit_gg/playit.toml"

# 1) Tải Pumpkin + playit nếu chưa có
if [ ! -x "$PUMPKIN_BIN" ] || [ ! -x "$PLAYIT_BIN" ]; then
  bash .devcontainer/setup.sh
fi

# 2) Ghi secret từ Codespaces secret PLAYIT_SECRET (nếu có và chưa có file)
#    -> Codespace mới vẫn dùng lại đúng agent/tunnel cũ => địa chỉ server cố định.
mkdir -p "$(dirname "$PLAYIT_CFG")"
if [ -n "$PLAYIT_SECRET" ] && [ ! -f "$PLAYIT_CFG" ]; then
  printf 'secret_key = "%s"\n' "$PLAYIT_SECRET" > "$PLAYIT_CFG"
  echo ">> Đã ghi playit secret từ biến PLAYIT_SECRET."
fi

# 3) Bật playit chạy nền
if [ ! -f "$PLAYIT_CFG" ]; then
  echo "!! CHƯA có playit secret ($PLAYIT_CFG)."
  echo "   Lấy secret tại https://playit.gg (Docker agent) rồi chạy:"
  echo "   printf 'secret_key = \"KEY\"\\n' > $PLAYIT_CFG"
  echo "   ... rồi chạy lại ./play.sh"
  echo "   (Hoặc lưu secret vào Codespaces secret tên PLAYIT_SECRET để tự động.)"
  exit 1
fi
pkill -f 'playit --socket-path' 2>/dev/null || true
sleep 1
nohup "$PLAYIT_BIN" --socket-path /tmp/playit.sock > playit.log 2>&1 &
echo ">> playit đang chạy nền (xem log: tail -f playit.log)"

# 4) Bật Pumpkin server (foreground). Đọc pumpkin.toml + world/ ở thư mục này.
echo ">> Khởi động Pumpkin server..."
exec "$PUMPKIN_BIN"
