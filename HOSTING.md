# Hướng dẫn host Pumpkin trên GitHub Codespaces + playit.gg + Cloudflare

Mô hình:

```
Người chơi  →  mc.tendomain.com  →  (Cloudflare DNS CNAME/SRV)  →  địa-chỉ.playit.gg  →  playit agent (trong Codespace)  →  Pumpkin :25565
```

- **Codespaces**: máy chạy server. Pumpkin là một file binary Rust, không cần Java và không cần EULA.
- **playit.gg**: tạo địa chỉ public TCP/UDP. Codespaces không mở được port TCP thuần ra ngoài.
- **Cloudflare** (tuỳ chọn): trỏ tên miền dễ nhớ về địa chỉ playit bằng CNAME + SRV.

Repo này có cấu trúc giống `minecraft-fabric-server`:

| Fabric                   | Repo này (Pumpkin)                                                           |
|--------------------------|------------------------------------------------------------------------------|
| `server.properties`      | `pumpkin.toml`                                                               |
| `world/`                 | `world/`, chép nguyên từ repo fabric                                         |
| `start-mc.sh`            | `start-mc.sh`: chỉ chạy server                                               |
| `play.sh`                | `play.sh`: bật playit chạy nền và server, một lệnh                           |
| `start.sh`, `Dockerfile` | `start.sh`, `Dockerfile`: chạy bằng Docker (Koyeb…)                          |
| `ops.json`, `whitelist.json` | `data/ops.json`, `data/whitelist.json` (tự tạo khi chạy lần đầu)         |

---

## Bước 1: Lấy playit secret để có địa chỉ cố định (làm 1 lần)

Mỗi Codespace mới là một máy mới. Nếu không có secret, playit sẽ coi đó là một agent mới, và **địa chỉ server sẽ đổi**. Lưu secret vào Codespaces thì mọi Codespace dùng chung một agent, nên địa chỉ giữ nguyên.

1. Vào https://playit.gg, đăng nhập, rồi **Add Agent** và chọn loại **Docker**. Copy giá trị `SECRET_KEY` mà nó hiện ra.
   (Nếu bạn đã có agent từ server fabric thì dùng lại secret đó. Địa chỉ sẽ y như cũ, chỉ nhớ đừng chạy 2 server cùng lúc.)
2. Trên web playit, ở agent đó: **Add Tunnel → Minecraft Java**, local `127.0.0.1:25565`.
3. Trên GitHub: **Settings (của tài khoản) → Codespaces → Secrets → New secret**:
   - Name: `PLAYIT_SECRET`
   - Value: secret vừa copy
   - Repository access: chọn repo `rust-server`

> Khi tạo Codespace, GitHub cũng sẽ nhắc bạn nhập `PLAYIT_SECRET`, vì nó được khai báo trong `devcontainer.json`.

## Bước 2: Mở Codespace

1. Vào repo, bấm **Code → Codespaces → Create codespace on main**.
2. Chờ build. `setup.sh` sẽ tự tải Pumpkin bản mới nhất (có kiểm tra SHA-256) và `playit` vào `~/bin`.

> ⚠️ Codespaces miễn phí tính giờ theo core: máy 2 core được khoảng 60 giờ/tháng. Codespace **tự tắt sau 30 phút không hoạt động**, và server tắt theo. Đây là môi trường để chơi tạm, không chạy 24/7 được.

## Bước 3: Chạy (1 lệnh)

```bash
./play.sh
```

- Lệnh này ghi `PLAYIT_SECRET` vào `~/.config/playit_gg/playit.toml`, bật playit chạy nền (log ở `playit.log`), rồi bật Pumpkin.
- Thấy `Server is now running` là vào được. Hãy dùng địa chỉ playit (hoặc tên miền Cloudflare) để vào.

Nếu chỉ muốn chạy server mà không cần playit: `bash start-mc.sh`.

## Bước 4 (tuỳ chọn): Trỏ tên miền qua Cloudflare

Giả sử bạn muốn dùng `mc.tendomain.com`, và playit cấp `your-id.craft.playit.gg:54321`.

**1) CNAME** (chọn DNS only, tức là đám mây xám):

| Type  | Name | Target                    | Proxy            |
|-------|------|---------------------------|------------------|
| CNAME | `mc` | `your-id.craft.playit.gg` | DNS only ☁️(xám) |

**2) SRV** (để người chơi khỏi phải gõ port):

| Type | Name                 | Service      | Proto  | Priority | Weight | Port    | Target                    |
|------|----------------------|--------------|--------|----------|--------|---------|---------------------------|
| SRV  | `_minecraft._tcp.mc` | `_minecraft` | `_tcp` | 0        | 0      | `54321` | `your-id.craft.playit.gg` |

Sau đó người chơi chỉ cần gõ **`mc.tendomain.com`**.

> ❗ Cloudflare bản miễn phí KHÔNG proxy được Minecraft (TCP thuần), nên luôn để **DNS only**.

---

## Thế giới (world/)

- `world/` được chép nguyên từ repo `minecraft-fabric-server`. Đã chạy thử: Pumpkin nạp được cả overworld, nether và end.
- **Block, item và dimension của mod** (như `superbwarfare:*`, `mahoutsukai`…) Pumpkin không biết, nên các chỗ đó sẽ thiếu hoặc thành block trống. Pumpkin là server vanilla, không chạy mod Fabric.
- `pumpkin.toml` để `[world.chunk] type = "anvil"` và nén `ZLib`, tức là giữ đúng định dạng `.mca` vanilla như Fabric. Nhờ vậy world vẫn mang ngược về Fabric được. **Đừng đổi sang `"pump"`**, vì đó là định dạng riêng của Pumpkin và chỉ chuyển được một chiều.
- **Lưu world** (Codespace bị xoá thì mất). Tắt server trước (gõ `stop` hoặc Ctrl+C), rồi chạy:
  ```bash
  git add world data pumpkin.toml && git commit -m "Backup world" && git push
  ```
- Muốn dùng thế giới khác: thay thư mục `world/` bằng một world vanilla bất kỳ (phải có `level.dat`). Muốn tạo world mới: xoá `world/`, đổi `seed` trong `pumpkin.toml` nếu muốn, rồi chạy lại.

## Cấu hình (pumpkin.toml)

Đã chuyển từ `server.properties` của fabric sang: độ khó Hard, `online_mode = false` (cho phép tài khoản không chính chủ), tối đa 5 người, view distance 10, simulation distance 5, cho bay, spawn protection 0, cùng motd như cũ. Telemetry của Pumpkin đã tắt.

> Lưu ý: Pumpkin tự ghi lại `pumpkin.toml` khi chạy (thêm giá trị mặc định, **xoá comment**). Vì vậy đừng ghi chú trong file đó.

- **OP cho mình**: trong console server gõ `op <tên_nhân_vật>`.

## Mod / plugin

- **Không** chạy được mod Fabric/Forge (`.jar`).
- Pumpkin có hệ thống plugin riêng (thư mục `plugins/`). Plugin được viết bằng Rust/WebAssembly qua `pumpkin-plugin-api`, nhưng tính năng này vẫn đang phát triển và còn ít plugin.

## Cập nhật Pumpkin

```bash
bash .devcontainer/setup.sh
```

Client Minecraft phải khớp phiên bản Pumpkin hỗ trợ. Bản hiện tại 0.3.0 dùng Java **26.4**, Bedrock **1.26.70**.

## Mẹo

- **Chạy nền** bằng `tmux`:
  ```bash
  tmux new -s mc './play.sh'      # Ctrl+B rồi D để thoát ra, tmux attach -t mc để vào lại
  ```
- **Bedrock**: Pumpkin cũng nghe UDP 19132. Muốn cho người chơi Bedrock vào, thêm một tunnel **Minecraft Bedrock** trên playit, trỏ về `127.0.0.1:19132`.
