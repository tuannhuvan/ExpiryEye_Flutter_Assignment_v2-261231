# Quy tắc phát triển giao diện Flutter (Frontend UI/UX Rules)

## 1. Design Tokens & Theme Nhất quán
- **Cấm hardcode màu sắc và cỡ chữ:** Mọi màu sắc phải lấy từ `Theme.of(context).colorScheme` và kiểu chữ lấy từ `Theme.of(context).textTheme`.
- **Spacing Tokens chuẩn:** Định nghĩa hằng số trong `AppTokens`:
  - `xxs = 4.0`, `xs = 8.0`, `sm = 12.0`, `md = 16.0`, `lg = 24.0`, `xl = 32.0`.
- **Bo góc & Đổ bóng:** Dùng `BorderRadius.circular(12)` cho thẻ thực phẩm (`FoodCard`) và `BorderRadius.circular(16)` cho hộp thoại/bottom sheet.

## 2. Quy tắc tối ưu Widget Tree & Hiệu năng
- **Ưu tiên widget nhẹ:** Dùng `SizedBox` tạo khoảng trống cố định, `Padding` tạo lề trong; chỉ dùng `Container` khi cần trang trí nền (`BoxDecoration`), viền hoặc đổ bóng.
- **Tránh lỗi Overflow:** Mọi `Text` nằm trong `Row` bắt buộc phải được bọc trong `Expanded` hoặc `Flexible` kèm `overflow: TextOverflow.ellipsis`.
- **Giữ cây Widget nông:** Khi một widget vượt quá 100 dòng code, tách thành các widget con có tên rõ nghĩa ở file riêng hoặc cùng thư mục `widgets/`.

## 3. Khả năng tiếp cận & Responsive (a11y & Multi-screen)
- **Vùng chạm tối thiểu (Touch Target):** Mọi nút bấm tương tác (nút chụp, nút xóa, checkbox đã dùng, chip chọn nhanh) phải có kích thước tối thiểu **48x48 dp**.
- **Breakpoints Responsive:**
  - `< 600 dp` (Mobile Portrait): Dùng `ListView.builder` 1 cột.
  - `600 - 900 dp` (Mobile Landscape / Tablet nhỏ): Dùng `GridView.builder` với `crossAxisCount: 2`.
  - `> 900 dp` (Tablet lớn / Desktop): Dùng `GridView.builder` với `crossAxisCount: 3` hoặc `4`.
