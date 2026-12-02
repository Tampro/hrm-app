# HRM App (Flutter) — hướng dẫn cho Claude

App nhân viên HRM (bundle `com.specom.hrm`, package Dart `attendance`). Gọi backend ERP `terp-be` qua gateway `:18080`. Kế hoạch và tiến độ: `docs/core/analysis/app/01-KeHoachPhatTrienApp.md`. Những gì BE cần làm cho App: `../terp-be/docs/erp/analysis/app/01-YeuCauBE-TuApp.md` (mã `APP-BE-xx`).

## Stack

- Flutter 3.50.1 / Dart 3.14, GetX (route, DI, `Obx`), dio, flutter_secure_storage, i18n ARB vi (mẫu) / en / ko.
- Android: AGP 9.3.1 (Kotlin có sẵn trong AGP, không dùng plugin `kotlin-android`), Gradle 9.5, JDK 21, Java/Kotlin target 17.
- Chỉ build/test được Android trên máy Windows này. iOS cần macOS.

## Cấu trúc

```
lib/core/        config/env.dart (API_BASE_URL) · network/api_client.dart · storage/ · ui/ (app_theme, TestId, test_ids)
lib/features/    code mới theo feature: <feature>/{data, presentation}, controller GetX
lib/view/        màn cũ (UI tĩnh) — chuyển dần sang features/ khi phase B/C chạm tới
lib/l10n/        app_{vi,en,ko}.arb → gen/ (sinh bằng `flutter gen-l10n`, không sửa tay)
test/            unit/widget test (dio mock)
e2e-mobile/      Appium + pytest, Page Object Model
```

## Quy ước

- **API**: mọi request đi qua `ApiClient` (`Get.find<ApiClient>()`), không tạo `Dio` mới. Đường dẫn không kèm `/api/v1`. `ApiClient` tự bóc envelope `{result, data}`; lỗi trả về là `ApiException(code, message, status, traceId)`. Hiển thị `message`: BE đã dịch theo `Accept-Language`.
- **Hồ sơ của tôi**: chỉ dùng các API `/me/...` (`/employees/me`, `/attendance/me/*`, `/notifications/me`…). Không gọi API quản trị kèm `employeeId` cho chức năng tự phục vụ. Nếu chưa có API `/me` phù hợp, ghi thành mục APP-BE trong tài liệu BE và hỏi lại, không cấp thêm quyền quản trị.
- **Thông báo lỗi**: `showError(message)` trong `core/ui/app_theme.dart`. Hàm này dùng `scaffoldMessengerKey.currentState`. **Không** dùng `ScaffoldMessenger.of(key.currentContext)` vì cách đó không hiện gì.
- **Chuỗi hiển thị**: thêm key vào **cả 3** file ARB, rồi chạy `flutter gen-l10n`. Không viết chuỗi cứng trong code mới.
- **Định danh cho test UI**: widget mà test cần bấm hoặc đọc phải bọc trong `TestId(TestIds.xxx, child: …)`. Khai báo id trong `lib/core/ui/test_ids.dart` và cập nhật `e2e-mobile/pages/screens.py` cùng lúc.
- **Cấu hình môi trường**: dùng `--dart-define=API_BASE_URL=…`. Mặc định là `10.0.2.2:18080` trên Android emulator và `localhost:18080` trên nền tảng khác. Không đọc `.env` lúc App chạy.
- Model: các field có thể `null`, id là `String`, parse thủ công bằng `fromJson`.

## Lệnh

```bash
flutter gen-l10n && flutter analyze && flutter test      # cổng kiểm tra (/check-project)
flutter build apk --debug                                 # build sạch lần đầu ~10 phút
cd e2e-mobile && python -m pytest                         # Appium trên emulator (/mobile-test)
```

Baseline ngày 2026-12-02: analyze có 0 error, 0 warning, 378 info; `flutter test` có 11 test; e2e có 3 test.

## Dữ liệu và tài khoản test

- Stack local: gateway `:18080`, realm `erp`. Mỗi service có swagger riêng ở `:180xx/swagger-ui.html` (employee 18083, attendance 18084, payroll 18086, iam 18081, notification 18097).
- Tài khoản test của App là nhân viên EMP000022, role EMPLOYEE, lưu trong `.env` với key `APP_TEST_USER`/`APP_TEST_PASSWORD`. Tài khoản HR/admin cũng nằm trong `.env`. **Claude không đọc được `.env`** (bị chặn trong `.claude/settings.json`), nên khi cần thì hỏi người dùng hoặc để code test tự đọc.
- `hr.user` chưa tạo được nhân viên (lỗi IAM_015, mục APP-BE-17); khi cần tạo thì dùng `company.admin`. API `PUT /employees/{id}` thay toàn bộ hồ sơ: đọc hồ sơ trước, gửi lại **mọi** field kể cả `banking`, sau đó so lại để chắc không mất dữ liệu.

## Git và GitHub

- Viết **bằng tiếng Anh** mọi nội dung đăng lên GitHub: tiêu đề và mô tả PR, comment, review, commit message. Khi trả lời người dùng trong chat thì vẫn dùng tiếng Việt.
- Đặt tên nhánh theo dạng `feat/…`, `fix/…`, `chore/…` và mở PR vào `main`.

## Skills

- Dùng cho repo này: `/check-project` (Flutter gates), `/mobile-test` (Appium), `/analyze-requirement`, `/hrm-design`.
- `/add-page`, `/add-api-service`, `/review-changes`, `/fix-pr-comment` được chép từ repo web `hrm-cms-frontend` (React, npm) và **chưa chỉnh cho Flutter**. Không áp dụng nguyên văn các bước npm/React trong đó cho repo này.

## Không làm

- Không sửa `lib/l10n/gen/*` hay `build/`.
- Không đổi bundle ID hoặc package Dart `attendance`, vì hàng trăm import đang phụ thuộc.
- Không bật lại màn tự đăng ký. Nhân viên do HR tạo; `/auth/register` là API tạo công ty mới.
