# Quy tắc cấu hình, Linting & Quản lý mã nguồn (DevOps Rules)

## 1. Kiểm soát chất lượng tĩnh (`analysis_options.yaml`)
Bật gói `package:flutter_lints/flutter.yaml` và kích hoạt bổ sung các quy tắc nghiêm ngặt:
```yaml
linter:
  rules:
    - prefer_const_constructors
    - prefer_const_declarations
    - prefer_final_fields
    - avoid_print
    - unawaited_futures
    - use_build_context_synchronously
```

## 2. Quản lý tệp tin & Git (`.gitignore`)
Đảm bảo bỏ qua các thư mục sinh tự động và cấu hình máy cá nhân:
- `.dart_tool/`, `.packages`, `build/`
- `.idea/`, `*.iml`, `.vscode/`
- `android/local.properties`, `android/key.properties`, `*.jks`
- `ios/Pods/`, `ios/.symlinks/`

## 3. Quy ước nhánh & Commit (Git Workflow)
- **Cấu trúc nhánh:** `main` (ổn định để demo), `dev` (tích hợp), `feat/<ten-tinh-nang>` (ví dụ: `feat/ocr-date-parser`, `feat/inventory-filter`).
- **Chuẩn Commit Message:**
  - `feat:` Thêm tính năng mới (ví dụ: `feat: implement camera scanner with flash toggle`).
  - `fix:` Sửa lỗi logic hoặc UI (ví dụ: `fix: prevent RenderFlex overflow on small screens`).
  - `refactor:` Tối ưu cấu trúc code không đổi nghiệp vụ.
  - `test:` Bổ sung Unit test hoặc Widget test.
  - `docs:` Cập nhật tài liệu kiến trúc hoặc README.
