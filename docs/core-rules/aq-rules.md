# Quy tắc đảm bảo chất lượng & Nghiệm thu (QA Rules)

## 1. Tiêu chuẩn chất lượng mã nguồn (Static Analysis)
- Chạy `flutter analyze` phải đạt **0 errors, 0 warnings**.
- Tỷ lệ bao phủ Unit Test đạt tối thiểu **80%** đối với các module thuần logic (`ExpiryDateParser`, `ExpiryScoringEngine`).

## 2. Ma trận kiểm thử 5 trạng thái UI bắt buộc
Mọi màn hình hiển thị dữ liệu động phải được kiểm tra đủ 5 trạng thái:
1. **Loading:** Hiển thị chỉ báo tải mượt mà khi đang đọc DB hoặc xử lý ảnh OCR.
2. **Success (Có dữ liệu):** Hiển thị đúng danh sách, màu sắc trạng thái và số lượng thống kê.
3. **Empty State (Không có dữ liệu):** Hiển thị minh họa thân thiện + nút CTA điều hướng nhanh sang màn hình Quét Camera.
4. **OCR Thất bại / Mờ nhãn:** Không crash app; chuyển sang màn hình Xác nhận kèm thông báo nhắc người dùng chọn ngày HSD thủ công.
5. **Từ chối quyền thiết bị:** Khi người dùng từ chối quyền Camera, hiển thị hộp thoại giải thích rõ ràng kèm nút mở Cài đặt hệ thống hoặc nút chọn ảnh từ Thư viện.

## 3. Kiểm thử kịch bản nghiệp vụ đầu cuối (E2E Demo Checklist)
- [ ] Mở app lần đầu không yêu cầu đăng nhập.
- [ ] Chụp ảnh bao bì có in rõ `HSD: 18/05/2026` $\rightarrow$ hệ thống điền đúng ngày `18/05/2026`.
- [ ] Chụp ảnh bao bì có cả `NSX: 10/05/2026` và `HSD: 18/05/2026` $\rightarrow$ hệ thống chọn đúng `18/05/2026` (không lấy nhầm NSX).
- [ ] Sửa số lượng và nơi lưu trữ tại màn hình Xác nhận $\rightarrow$ bấm Lưu $\rightarrow$ Trang chủ cập nhật ngay chỉ số thống kê.
- [ ] Tìm kiếm theo tên và lọc theo trạng thái "Sắp hết hạn" hoạt động chính xác.
- [ ] Đánh dấu "Đã dùng" một thực phẩm $\rightarrow$ món biến mất khỏi danh sách cảnh báo và lịch nhắc nhở tương ứng bị hủy.
