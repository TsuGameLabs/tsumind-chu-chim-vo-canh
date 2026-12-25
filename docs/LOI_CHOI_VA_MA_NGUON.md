# Chú Chim Vỗ Cánh

Trò chơi (app Android Flutter) mang bản sắc Núi Cấm (Thất Sơn, An Giang): điều khiển chú chim sáo bay qua các
vách đá, nhặt trái thốt nốt để thêm điểm.

## Lối chơi

- Nhấp / chạm hoặc phím Space: chim vỗ cánh. Mỗi vách đá vượt qua: +1 điểm và tiến độ Level.
- Trái thốt nốt (xuất hiện từ vách thứ 3, giữa hai vách): +2 điểm, không tính vào tiến độ Level.
- Sáu chặng tăng dần tốc độ, thu hẹp khe: Chân núi, Hồ Thủy Liêm, Rừng thốt nốt, Vách đá, Mây mù, Vồ Bồ Hong.
- Chủ đề: Ban ngày / Hoàng hôn / Ban đêm. Kỷ lục lưu ngay trên máy.

## Mã nguồn

App Android ở `app/` (xem `README.md`): luật bay và số liệu chặng ở `app/lib/loi/the_gioi.dart` (giữ đúng số liệu bản web cũ),
cảnh Núi Cấm vẽ thủ tục ở `app/lib/giao_dien/canh.dart`, màn bay `Ticker` + `CustomPainter`, không ảnh ngoài. Bản web cũ (`web/`,
cả âm thanh sinh bằng `tools/sinh-tai-nguyen.py`) đã gỡ 26/12/2026 (ADR-0003 game-kit mục 4.4), còn trong lịch sử git.

## Chạy

`cd app && flutter run` (máy thật hoặc giả lập Android 7.0+).
