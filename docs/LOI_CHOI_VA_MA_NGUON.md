# Chú Chim Vỗ Cánh

Trò chơi canvas (JavaScript thuần) mang bản sắc Núi Cấm (Thất Sơn, An Giang): điều khiển chú chim sáo bay qua các
vách đá, nhặt trái thốt nốt để thêm điểm.

## Lối chơi

- Nhấp / chạm hoặc phím Space: chim vỗ cánh. Mỗi vách đá vượt qua: +1 điểm và tiến độ Level.
- Trái thốt nốt (xuất hiện từ vách thứ 3, giữa hai vách): +2 điểm, không tính vào tiến độ Level.
- Sáu chặng tăng dần tốc độ, thu hẹp khe: Chân núi, Hồ Thủy Liêm, Rừng thốt nốt, Vách đá, Mây mù, Vồ Bồ Hong.
- Chủ đề: Ban ngày / Hoàng hôn / Ban đêm. Bảng xếp hạng lưu cục bộ (`localStorage`).

## Mã nguồn

- `web/game/main.js` - vòng lặp, điểm, Level, giao diện; `web/game/systems.js` - sinh vách đá + trái, va chạm.
- `web/game/canh-nui-cam.js` - vẽ toàn bộ hình ảnh (nền nhiều lớp cuộn thị sai, vách đá, chim sáo, trái thốt nốt,
  ruộng lúa); không dùng ảnh ngoài. Âm thanh: `web/assets/sfx/` (sinh bằng `python3 -I tools/sinh-tai-nguyen.py`).
- `web/engine/` - ECS tối giản, vật lý, đầu vào, âm thanh, khớp canvas theo màn hình.

## Chạy

`npm run dev` ở gốc repo rồi mở http://127.0.0.1:4100/ (áp đúng CSP của `web/_headers`). Cài đặt: âm thanh,
trọng lực, lực nhảy, "Làm nét hiệu ứng" (hiện khung va chạm; phím D).
