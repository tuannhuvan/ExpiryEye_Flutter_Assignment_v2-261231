# Thư viện Prompt chuẩn hóa cho phát triển ExpiryEye

Sử dụng các prompt mẫu dưới đây để yêu cầu AI hỗ trợ viết code đúng chuẩn kiến trúc của dự án:

## Prompt 1: Sinh Design System & Theme (Material 3)
> "Đóng vai Senior Flutter Developer. Dựa trên `docs/core-rules/fe-rules.md`, hãy viết file `lib/core/constants/app_tokens.dart` và `lib/core/theme/app_theme.dart` sử dụng Material 3. Định nghĩa đầy đủ spacing tokens (4, 8, 12, 16, 24, 32), border radius (12, 16), LightTheme và DarkTheme, cùng bộ màu ngữ nghĩa cho 3 trạng thái thực phẩm: Còn hạn (Xanh lá), Sắp hết hạn (Cam hổ phách), Hết hạn (Đỏ)."

## Prompt 2: Sinh Pure Dart OCR Date Parser & Unit Test
> "Dựa trên thuật toán chấm điểm trong `docs/domain/scoring-engine.md`, hãy viết lớp pure Dart `ExpiryDateParser` nhận vào `String rawText` và trả về `OcrDraftResult`. Hỗ trợ các định dạng `dd/MM/yyyy`, `dd-MM-yy`, `MM/yyyy`, tự động sửa lỗi OCR cơ bản (O->0), ưu tiên từ khóa HSD/EXP và loại trừ NSX/MFG. Kèm theo file unit test đầy đủ các trường hợp biên."

## Prompt 3: Sinh Màn hình Xác nhận OCR (Sửa 1 chạm)
> "Dựa trên `docs/architecture/ba-architecture.md` và `docs/core-rules/ba-rules.md`, hãy viết `OcrConfirmPage` nhận `OcrDraftResult`. Hiển thị ảnh preview nhãn thực phẩm ở trên cùng, form điền sẵn Tên, ngày HSD (kèm nút chọn nhanh +3 ngày, +7 ngày, +1 tháng và DatePicker), nút +/- số lượng, và ChoiceChip chọn nơi lưu trữ (Ngăn mát, Ngăn đông, Tủ khô). Nếu `needsManualDateEntry == true`, hiển thị cảnh báo màu cam yêu cầu chọn ngày thủ công trước khi bật nút Lưu."

## Prompt 4: Sinh Màn hình Kho thực phẩm Responsive
> "Viết `InventoryPage` tuân thủ `docs/core-rules/fe-rules.md`. Có thanh tìm kiếm theo tên, bộ lọc ChoiceChip (Tất cả, Sắp hết hạn, Còn dùng tốt, Hết hạn). Sử dụng `LayoutBuilder` để hiển thị `ListView.builder` khi width < 600dp và `GridView.builder` 2-3 cột khi width >= 600dp. Xử lý đầy đủ trạng thái Loading, Empty state (kèm nút Quét ngay) và Error."
