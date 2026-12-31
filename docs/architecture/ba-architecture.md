# Business & System Architecture - ExpiryEye (Flutter)

## 1. Tổng quan bài toán & Mục tiêu
**ExpiryEye** là ứng dụng di động quản lý tủ lạnh thông minh theo hướng **Camera-first** nhằm giảm thiểu lãng phí thực phẩm.
- **Vấn đề cốt lõi:** Người dùng thường quên hạn sử dụng thực phẩm đã mua; việc nhập liệu thủ công gây phiền toái khiến họ bỏ cuộc.
- **Giải pháp:** Mở camera $\rightarrow$ Chụp nhãn/bao bì $\rightarrow$ AI/OCR bóc tách tên & hạn sử dụng $\rightarrow$ Xác nhận nhanh 1 chạm $\rightarrow$ Tự động phân loại và nhắc nhở trước hạn.

## 2. Kiến trúc phân tầng (3-Layer Architecture)
Ứng dụng tuân thủ chặt chẽ luồng dữ liệu một chiều từ ngoài vào trong:

```text
[UI Widgets (Presentation Layer)]
       │  (User Intent: chụp ảnh, sửa nháp, đánh dấu đã dùng)
       ▼
[Controllers / Notifiers (State Layer)]
       │  (Business Flow, Validation, Optimistic UI Update)
       ▼
[Repositories (Domain/Data Contract)]
       │  (Trừu tượng hóa nguồn dữ liệu)
       ▼
[Data Sources: Camera/ML Kit OCR | SQLite/Drift | Local Notifications]
```

## 3. Cấu trúc 6 màn hình tối thiểu (MVP)
1. **01 - Trang chủ (`HomePage`):** Thống kê nhanh (Sắp hết hạn, Còn dùng tốt, Hết hạn), danh sách ưu tiên theo ngày gần nhất, nút Quét (Camera) nổi bật ở trung tâm.
2. **02 - Camera quét (`ScannerPage`):** Khung ngắm trực quan, nút chụp, bật/tắt đèn flash, nút chọn ảnh từ thư viện, xử lý từ chối quyền Camera.
3. **03 - Xác nhận OCR (`OcrConfirmPage`):** Điền sẵn Tên, HSD, Số lượng, Nơi lưu trữ; hỗ trợ sửa nhanh 1 chạm (DatePicker, chip chọn kho, nút +/-).
4. **04 - Kho thực phẩm (`InventoryPage`):** Lọc theo trạng thái (Tất cả / Còn hạn / Sắp hết hạn / Hết hạn) và tìm kiếm theo tên.
5. **05 - Chi tiết thực phẩm (`FoodDetailPage`):** Hiển thị ảnh chụp nhãn, đếm ngược ngày hết hạn, trạng thái màu, thao tác Đánh dấu đã dùng hoặc Xóa.
6. **06 - Thông báo (`NotificationsPage`):** Cấu hình mốc nhắc trước hạn (ví dụ: trước 1, 2, 3 ngày), danh sách nhắc nhở và điều hướng thẳng vào chi tiết món khi chạm.

## 4. Nguyên tắc kiến trúc bắt buộc
- **Local-First & No-Auth Barrier:** Dữ liệu lưu cục bộ trên thiết bị trước; cho phép người dùng trải nghiệm ngay luồng quét chính mà không bắt buộc đăng ký tài khoản.
- **Human-in-the-Loop OCR:** Kết quả OCR chỉ tạo bản nháp (`Draft`); hệ thống không tự lưu chính thức nếu thiếu bước xác nhận của người dùng.
