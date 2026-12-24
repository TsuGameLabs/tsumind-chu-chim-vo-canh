# Nhật ký thay đổi

Định dạng theo `.standards/docs/VERSIONING.md` mục 3.

## [Chưa phát hành]

### Đổi
- **Bỏ chơi trên trình duyệt** (ADR-0002 game-kit Phase G2, chủ dự án 25/12/2026): `web/index.html` thành trang giới thiệu app
  Android, sinh bởi `tsumind-game-kit/tools/sinh-gioi-thieu.mjs` từ `danh-muc.json` (chỉ HTML + CSS `shared/gioi-thieu.css`,
  JSON-LD `SoftwareApplication`); ảnh chụp app thật ở `web/anh/` (dựng từ app bằng `flutter test`, WebP 540 px). Gỡ mã chơi web
  (vẫn còn trong lịch sử git). `tools/kiem-tra.mjs` (khung) cho phép không gian tên `schema.org`.

### Đổi
- Đổi tên TsuDEV → TsuMIND (TM7, 01/12/2026): khung `tsumind-*` (chân trang, lõi game, biểu tượng TsuMIND), `<head>` sinh bởi `chuan-hoa-tsumind.py` (tiêu đề `| TsuMIND`), README / giấy phép / `package.json` `@tsumind/*`, kiểm tên nghiêm thoát 0 (ngoại lệ ở `allowlist-legacy.txt`). Tên miền giữ `*.tsudev.com` tới khi `tsumind.com` trả 200 (`docs/PLAN.md` Phase TM7b).

### Đổi
- Bản sắc riêng Núi Cấm (12/11/2026, chủ project chọn): nhân vật chim sáo, chướng ngại là vách đá có rêu / rễ treo,
  nền dãy Thất Sơn có tượng Phật trên đỉnh, mây mù, hàng thốt nốt, ruộng lúa, cuộn thị sai; vẽ thủ tục trên canvas
  (`web/game/canh-nui-cam.js`), bỏ spritesheet cũ. Sáu chặng: Chân núi, Hồ Thủy Liêm, Rừng thốt nốt, Vách đá, Mây mù,
  Vồ Bồ Hong. Canvas vẽ theo `devicePixelRatio` (sắc nét).

### Thêm
- Vật phẩm trái thốt nốt giữa các vách đá: +2 điểm (Level vẫn tính theo số vách đá đã vượt); ô HUD "Thốt nốt" (12/11/2026).

### Bảo mật
- CSP bỏ `'unsafe-inline'` (script-src + style-src) (12/11/2026): game không có mã / kiểu nội tuyến, chỉ cần bỏ khỏi `style-src`.
- `kiem-tra` (khung): chặn `'unsafe-inline'` trong `_headers`, `<script>` / `<style>` / `style=""` / `on*=""` nội tuyến
  trong HTML và chuỗi `style=""` trong mã nguồn JS.

### Thêm
- Triển khai production https://chu-chim-vo-canh.tsudev.com (Cloudflare Pages `tsudev-chu-chim-vo-canh`) (12/11/2026).
- Repo độc lập trong hệ sinh thái tsudev (12/11/2026): bộ quy ước tsudev v3.5.0, nhận diện tsudev (siêu dữ liệu,
  chân trang, token, bộ favicon / og-image / manifest), CSP, cổng kiểm `kiem-tra` + CI + hook gitleaks.

### Sửa
- `<html data-theme="dark">`, `<body data-platform="web">`: token màu tsudev có giá trị (12/11/2026).
- `kiem-tra`: trong bản build bỏ qua `http://localhost` trần (không cổng, không đường dẫn) - thư viện dùng làm URL gốc
  để phân tích đường dẫn, không gọi mạng; mã nguồn vẫn bắt mọi dạng (12/11/2026).
