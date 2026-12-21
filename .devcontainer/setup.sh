#!/usr/bin/env bash
# Chạy 1 lần khi Codespace được tạo: tải Pumpkin (binary build sẵn) và playit agent.
# Chạy lại file này bất cứ lúc nào để cập nhật Pumpkin lên release mới nhất.
set -euo pipefail

BIN="$HOME/bin"
mkdir -p "$BIN"

PUMPKIN_URL="https://github.com/pumpkin-mc/pumpkin/releases/latest/download"
ASSET="pumpkin-X64-Linux"

echo ">> Tải Pumpkin ($ASSET) từ release mới nhất..."
tmp="$(mktemp -d)"
curl -fL -o "$tmp/$ASSET" "$PUMPKIN_URL/$ASSET"
curl -fsL -o "$tmp/checksums.sha256" "$PUMPKIN_URL/checksums.sha256"

echo ">> Kiểm tra SHA-256..."
(cd "$tmp" && grep " $ASSET\$" checksums.sha256 | sha256sum -c -)

install -m 755 "$tmp/$ASSET" "$BIN/pumpkin"
rm -rf "$tmp"

echo ">> Tải playit agent..."
curl -fL -o "$BIN/playit" \
  https://github.com/playit-cloud/playit-agent/releases/latest/download/playit-linux-amd64
chmod +x "$BIN/playit"

# Thêm vào PATH cho các phiên bash sau này
if ! grep -q 'HOME/bin' "$HOME/.bashrc" 2>/dev/null; then
  echo 'export PATH="$HOME/bin:$PATH"' >> "$HOME/.bashrc"
fi

echo ">> Xong."
echo ">> Pumpkin: ~/bin/pumpkin"
echo ">> playit:  ~/bin/playit"
