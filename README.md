<img src="web/shared/tsumind-symbol-128.webp" alt="TsuMIND" width="48" height="48" />

# Chú Chim Vỗ Cánh

Điều khiển chú chim sáo vỗ cánh bay qua các vách đá Núi Cấm (An Giang), nhặt trái thốt nốt để thêm điểm. Sáu chặng từ Chân núi tới Vồ Bồ Hong, rèn tập trung và phản xạ.

Một sản phẩm của [TsuMIND](https://tsudev.com) (thương hiệu trò chơi: TsuGameLabs). <!-- TMNC-EXCEPTION: tên miền cũ còn phục vụ tới khi tsumind.com trả 200 (TM4/TM6) -->

- **Hạng sản phẩm**: C - ngoại tuyến (`AUTH_AND_ACCOUNT.md` mục 1): mở ra là chơi, không tài khoản, không máy chủ.
- **Thể loại**: Trò chơi hành động
- **Tên miền**: https://chu-chim-vo-canh.tsumind.com (Cloudflare Pages `tsudev-chu-chim-vo-canh`; `chu-chim-vo-canh.tsudev.com` vẫn chạy song song tới TM11) <!-- TMNC-EXCEPTION: tên miền cũ song song + tên Pages project đang chạy (D-07) -->
- **Repo**: `TsuGameLabs/tsumind-chu-chim-vo-canh` (private) - danh mục chung ở `TsuGameLabs/tsumind-game-kit`.

## App Android (ADR-0002 game-kit: app cài đặt, Android trước)

Từ 25/12/2026 trò chơi phát hành bằng **app Android** (`app/`, Flutter 3.50.3, `com.tsumind.chuchimvocanh`); bản chơi trên trình
duyệt sẽ thay bằng trang giới thiệu (Phase G2 game-kit). App không có quyền mạng, không quảng cáo, không thu thập dữ liệu.

```bash
cd app
flutter pub get
flutter analyze --fatal-infos && flutter test          # lõi vật lý + giao diện
flutter run --profile                                  # đo khung hình trên máy thật (DevTools)
flutter build apk --release --split-per-abi --target-platform android-arm,android-arm64
```

| Phần | Nơi |
| --- | --- |
| Thế giới Dart thuần (không Flutter) | `app/lib/loi/the_gioi.dart` - 6 chặng giữ số liệu bản web, vật lý bước cố định 1/120 giây, va chạm tha lỗi 4 px |
| Giao diện | `app/lib/giao_dien/` - `canh.dart` vẽ cảnh Núi Cấm (chuyển từ `web/game/canh-nui-cam.js`), màn bay `Ticker` + `CustomPainter`, cảnh sắc, kỷ lục |
| Khung chung (chép từ game-kit, KHÔNG sửa) | `app/goi/tsumind_game_kit/` |
| CI | `.github/workflows/android.yml` - phân tích, test, APK tách ABI + AAB, kiểm quyền, tải ≤ 10 MiB |

## Bản web cũ (chờ thay bằng trang giới thiệu)

Yêu cầu: Node >= 22, `gitleaks` (hook pre-commit bắt buộc), bash.

```bash
npm run prepare       # bật hook .githooks/pre-commit (một lần sau khi clone)
npm run dev           # http://127.0.0.1:4100/ - áp đúng CSP của web/_headers
npm run kiem-tra      # cổng kiểm game: tham chiếu, CSP, nhận diện TsuMIND, tài sản bắt buộc, gitleaks
npm run check-standards   # cổng kiểm quy ước TsuMIND
```

## Cấu trúc

```
web/                 gốc phục vụ - deploy thẳng thư mục này (Cloudflare Pages)
web/_headers         CSP + tiêu đề bảo mật
web/shared/          token TsuMIND, chân trang TsuMIND, style chung game (đồng bộ từ tsumind-game-kit - đừng sửa tại đây)
docs/                tài liệu riêng của repo
logs/                STATE.md, LOCKS.md, handover/ - phối hợp giữa các phiên
.standards/          bản sao CHỈ-ĐỌC bộ quy ước TsuMIND
tools/, .githooks/   công cụ + hook (đồng bộ từ tsumind-game-kit)
```

## Phát hành

Pages project riêng cho game; deploy `web/` từ đúng `origin/main` sau khi `npm run kiem-tra` và
`npm run check-standards` đạt. Phiên bản và CHANGELOG theo `.standards/docs/VERSIONING.md`.

Bảo mật: `SECURITY.md`. Ghi công: `NOTICE.md`. Giấy phép: `LICENSE`.
