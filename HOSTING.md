# Hướng dẫn host Pumpkin trên GitHub Codespaces + playit.gg

Mô hình:

```
Người chơi  →  địa-chỉ.playit.gg  →  playit agent (trong Codespace)  →  Pumpkin :25565
```

- **Codespaces**: máy chạy server. Pumpkin là một file binary Rust duy nhất, không cần Java.
- **playit.gg**: tạo địa chỉ TCP/UDP public. Codespaces chỉ forward được HTTP, không mở được port TCP thuần ra ngoài, nên cần playit.
- (Tuỳ chọn) **Cloudflare**: trỏ tên miền riêng về playit bằng bản ghi CNAME + SRV. Cách làm giống repo `minecraft-fabric-server`.

---

## Bước 1: Mở Codespace

1. Vào repo trên GitHub, bấm nút **Code** → tab **Codespaces** → **Create codespace on main**.
2. Chờ build. Devcontainer sẽ tự tải bản Pumpkin mới nhất (kèm kiểm tra SHA-256) và `playit` vào `~/bin`.
3. Kiểm tra: `ls ~/bin` phải có `pumpkin` và `playit`.

> ⚠️ Codespaces miễn phí có giới hạn giờ mỗi tháng (tính theo core-giờ: máy 2 core thì được khoảng 60 giờ) và **tự tắt sau 30 phút không hoạt động**. Khi đó server cũng tắt theo. Repo để máy 2 core / 4 GB cho tiết kiệm, vì Pumpkin rất nhẹ.

## Bước 2: Chạy server (Terminal 1)

```bash
bash start-mc.sh
```

- Server chạy trong thư mục `server/`. Lần chạy đầu, Pumpkin tự tạo file config (`.toml`) và thế giới trong thư mục này.
- Server nghe ở `localhost:25565` (Java Edition).
- Muốn chỉnh config (online-mode, số người chơi, seed…), hãy sửa các file `.toml` mà Pumpkin tạo trong `server/` rồi khởi động lại server.

## Bước 3: Chạy playit (Terminal 2)

Mở terminal mới (dấu `+` trong panel Terminal), rồi chạy:

```bash
~/bin/playit
```

- Lần đầu, playit in ra một **link claim** (ví dụ `https://playit.gg/claim/xxxx`). Mở link, đăng nhập playit, rồi bấm **Claim agent**.
- Trên web playit, vào **Tunnels → Add Tunnel → Minecraft Java** và trỏ local về `127.0.0.1:25565`.
- playit cấp cho bạn một địa chỉ, ví dụ `something.craft.playit.gg` hoặc `something.playit.gg:54321`. Dán địa chỉ đó vào Minecraft (Multiplayer → Add Server).

> 💡 Pumpkin còn hỗ trợ **Bedrock** (UDP 19132). Muốn cho người chơi Bedrock vào, hãy thêm một tunnel **Minecraft Bedrock** trỏ về `127.0.0.1:19132`.

## Bước 4 (tuỳ chọn): Trỏ tên miền qua Cloudflare

Giả sử bạn muốn dùng `mc.tendomain.com`, và playit cấp cho bạn `your-id.craft.playit.gg:54321`.

Vào **Cloudflare → domain của bạn → DNS → Add record**:

**1) CNAME** (chọn DNS only, tức là bấm cho đám mây cam chuyển sang xám):

| Type  | Name | Target                    | Proxy            |
|-------|------|---------------------------|------------------|
| CNAME | `mc` | `your-id.craft.playit.gg` | DNS only ☁️(xám) |

Khi đó người chơi vào bằng `mc.tendomain.com:54321`.

**2) SRV** (để người chơi khỏi phải gõ port):

| Type | Name                 | Service      | Proto  | Priority | Weight | Port    | Target                    |
|------|----------------------|--------------|--------|----------|--------|---------|---------------------------|
| SRV  | `_minecraft._tcp.mc` | `_minecraft` | `_tcp` | 0        | 0      | `54321` | `your-id.craft.playit.gg` |

Sau đó người chơi chỉ cần gõ **`mc.tendomain.com`**.

> ❗ Cloudflare bản miễn phí KHÔNG proxy được Minecraft (TCP thuần), nên luôn để **DNS only**. Nếu port của playit thay đổi, hãy sửa lại Port trong bản ghi SRV.

## Lưu thế giới

Codespace bị xoá thì dữ liệu mất theo. Vì vậy, thỉnh thoảng hãy commit thư mục `server/` lên GitHub:

```bash
git add server && git commit -m "Backup world" && git push
```

(Nên tắt server trước khi commit để file thế giới không bị ghi dở.)

## Cập nhật Pumpkin

```bash
bash .devcontainer/setup.sh
```

Lệnh này tải lại bản release mới nhất. Phiên bản Minecraft của client phải khớp với phiên bản mà Pumpkin hỗ trợ (xem trang Releases của pumpkin-mc/pumpkin).

## Mẹo

- **Chạy nền** để đóng tab terminal mà server vẫn chạy:
  ```bash
  tmux new -d -s mc 'bash start-mc.sh'
  tmux new -d -s playit '~/bin/playit'
  tmux attach -t mc        # xem console; Ctrl+B rồi D để thoát ra
  ```
- Pumpkin vẫn đang phát triển, nên một số tính năng vanilla có thể chưa có hoặc còn lỗi.
