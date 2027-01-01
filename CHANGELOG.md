# Nhật ký thay đổi

Định dạng theo `.standards/docs/VERSIONING.md` mục 3.

## [Chưa phát hành]

## [1.2.1] - 02/01/2027

### Sửa

- Hình không còn khựng mỗi khi phát tiếng.

## [1.2.0] - 02/01/2027

### Đổi
- Mục Quyền riêng tư ở màn Giới thiệu chỉ nói nơi lưu tiến độ và các kết nối mạng.
- Vách đá vẽ lại: mép đá cong mềm, kết cấu đá thật, khe nứt và thớ đá, rêu bám mép, dây leo ở vách trên, thảm cỏ và hoa dại ở vách dưới. Màu đá theo đúng cảnh ban ngày, hoàng hôn, ban đêm.
- Cách tính va chạm giữ nguyên.

## [1.1.2] - 01/01/2027

### Đổi
- Có bản mới khi đang chơi thì màn "Cần cập nhật ứng dụng" chờ tới hết ván (tối đa 10 phút), không làm mất ván và kết quả.
- Kết quả luôn được ghi xuống máy trước khi màn này hiện. Chú Chim: điểm đang bay cũng được tính.

## [1.1.0] - 30/12/2026

### Thêm
- Bay tập: vào thẳng chặng đã từng bay tới để luyện, không tính kỷ lục.
- Sau khi tạm dừng, đếm 3-2-1 rồi chim mới bay tiếp, không rơi hẫng.
- Bộ âm thanh riêng tự tổng hợp cho chạm, đúng, sai, thắng thay tiếng "tách" của hệ thống; tắt được trong Cài đặt.

### Đổi
- Giao diện riêng (phiếu game-kit BG-0043): màn chính là cảnh Núi Cấm có chim sáo bay vào, tên game trên đám mây, nút là biển gỗ.
- Vách đá nhiều mặt cạnh, phình dần xa miệng khe, có rêu, dây leo và hoa; khung va chạm và độ khó giữ nguyên.
- Chim vẽ lại theo chim sáo nâu thật: đầu đen, mắt và mỏ vàng, mảng trắng ở cánh, đuôi xoè mút trắng. Cánh dựng theo khớp vai - cổ tay
  với từng lớp lông: đập xuống thì sải rộng, kéo lên thì gập lại, dang lượn khi rơi; mỗi lần chạm là một nhịp đập mới. Khung va chạm giữ nguyên.
- Mây, cây thốt nốt, trái thốt nốt và tượng Phật trên đỉnh núi vẽ lại rõ hình hơn.
- Chặng Hồ Thủy Liêm có mặt hồ, chặng Mây mù có sương sau vách. Góc màn có đường lên núi sáu chặng.
- Chọn cảnh sắc bằng tranh lớn; màn Kỷ lục có sườn núi ghi mốc sao.

### Sửa
- Chế độ Tối: chữ và nút màu nhấn đạt tương phản 4,5:1. Cỡ chữ hệ thống 2,0 không còn tràn. Điểm số đọc được trên mọi cảnh trời.

### Thêm
- App Android `app/` (Flutter 3.50.3, `com.tsumind.chuchimvocanh`, ADR-0002 game-kit Phase G4): giữ 6 chặng và mọi số liệu bản web
  (trọng lực, lực vỗ, tốc độ, nhịp sinh vách, khe, trái thốt nốt +2), thế giới rộng theo tỉ lệ màn (cao 480 cố định), vật lý bước cố
  định 1/120 giây đồng bộ vsync (60/90/120 Hz cùng kết quả), cảnh Núi Cấm vẽ bằng `CustomPainter` với 3 cảnh sắc + chế độ theo giờ,
  toàn màn hình, sao theo chặng, kỷ lục, tạm dừng/tự dừng khi rời app (vòng lặp dừng hẳn, không tốn pin), không quyền mạng.
  13 test (10 lõi + 3 giao diện). CI `android.yml`.

### Sửa
- App: màn điện thoại dọc chỉ thấy ~221/320 điểm ảnh bề ngang thế giới (co theo chiều cao) - tầm nhìn phía trước chim ngắn gần
  một nửa so với bản web. Nay co theo chiều chật hơn, phần dư kéo dài bầu trời (65%) và ruộng lúa (35%). (mã ở commit 6dd0c9a)
- App: lỗ hổng có từ bản web - trần chim là y = -50 nhưng vách trên chỉ va từ y = 0, chim bay vòng qua phía trên vách được.
  Nay vách trên va và vẽ tới mép trên màn; có test. (mã ở commit 6dd0c9a)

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
