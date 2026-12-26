<img src="app/assets/logo.png" alt="Chú Chim Vỗ Cánh" width="48" height="48" />

# Chú Chim Vỗ Cánh

Điều khiển chú chim sáo vỗ cánh bay qua các vách đá Núi Cấm (An Giang), nhặt trái thốt nốt để thêm điểm. Sáu chặng từ Chân núi tới Vồ Bồ Hong, rèn tập trung và phản xạ.

Một sản phẩm của [TsuMIND](https://tsudev.com) (thương hiệu trò chơi: TsuGameLabs). <!-- TMNC-EXCEPTION: tên miền cũ còn phục vụ tới khi tsumind.com trả 200 (TM4/TM6) -->

- **Hạng sản phẩm**: C - ngoại tuyến (`AUTH_AND_ACCOUNT.md` mục 1): mở ra là chơi, không tài khoản, không máy chủ.
- **Thể loại**: Trò chơi hành động
- **Trang giới thiệu**: https://game.tsumind.com/chu-chim-vo-canh/ (dựng từ `TsuGameLabs/tsumind-game-kit`, ADR-0003). Tên miền cũ
  `chu-chim-vo-canh.tsumind.com` / `chu-chim-vo-canh.tsudev.com` chuyển hướng 301 về đó (26/12/2026). <!-- TMNC-EXCEPTION: tên miền cũ đang chuyển hướng (D-07) -->
- **Tải app**: https://github.com/TsuGameLabs/tsumind-chu-chim-vo-canh-releases/releases/latest (APK ký, kèm `SHA256SUMS.txt`)
- **Repo**: `TsuGameLabs/tsumind-chu-chim-vo-canh` (private) - danh mục chung ở `TsuGameLabs/tsumind-game-kit`.

## App Android (ADR-0002 game-kit: app cài đặt, Android trước)

Từ 25/12/2026 trò chơi phát hành bằng **app Android** (`app/`, Flutter 3.50.3, `com.tsumind.chuchimvocanh`); bản chơi trên
trình duyệt (`web/`) đã gỡ 26/12/2026 (ADR-0003 game-kit mục 4.4), còn trong lịch sử git. App không có quyền mạng, không quảng cáo, không thu thập dữ liệu.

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

## Cổng kiểm

Yêu cầu: Node >= 22, `gitleaks` (hook pre-commit bắt buộc), bash.

```bash
npm run prepare           # bật hook .githooks/pre-commit (một lần sau khi clone)
npm run kiem-tra          # cổng kiểm khung: LF, tệp bí mật, gitleaks, dấu vết hệ thống cũ (repo chỉ còn app)
npm run check-standards   # cổng kiểm quy ước TsuMIND
```

## Cấu trúc

```
app/                 app Android Flutter (luật chơi, giao diện, test, tool/chup_anh_test.dart)
app/goi/             gói tsumind_game_kit chép từ game-kit (đừng sửa tại đây)
brand/nguon/         logo gốc của game
docs/                tài liệu riêng của repo
logs/                STATE.md, LOCKS.md, handover/ - phối hợp giữa các phiên
.standards/          bản sao CHỈ-ĐỌC bộ quy ước TsuMIND
tools/, .githooks/   công cụ + hook (đồng bộ từ tsumind-game-kit)
```

## Phát hành

CI (`.github/workflows/android.yml`) dựng APK tách ABI trên mỗi lượt `main`; chủ dự án ký ngoại tuyến và đăng lên
`TsuGameLabs/tsumind-chu-chim-vo-canh-releases` bằng `tools/ky-phat-hanh-apk.sh` của game-kit (`docs/PHAT_HANH.md` ở đó). Dấu vân tay
chứng chỉ ký (SHA-256): `ED:39:25:84:90:1F:FA:17:0B:87:91:97:25:A9:93:D8:BC:A6:D8:2E:4F:24:CD:64:61:05:D3:65:ED:4D:BC:A9`.
Phiên bản và CHANGELOG theo `.standards/docs/VERSIONING.md`.

Bảo mật: `SECURITY.md`. Ghi công: `NOTICE.md`. Giấy phép: `LICENSE`.
