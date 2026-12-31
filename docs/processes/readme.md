# ExpiryEye - Tủ lạnh thông minh giảm lãng phí thực phẩm

Ứng dụng di động phát triển bằng **Flutter & Dart** theo hướng tiếp cận **Camera-first**, giúp người dùng quét nhãn thực phẩm bằng camera, tự động nhận diện tên và hạn sử dụng qua AI/OCR, quản lý tồn kho và nhận thông báo nhắc nhở trước khi thực phẩm hết hạn.

## 1. Tính năng chính (MVP)
- **Quét nhãn thông minh (Camera + OCR):** Chụp trực tiếp bao bì (hỗ trợ đèn flash) hoặc chọn ảnh từ thư viện; tự động bóc tách tên, khối lượng và hạn sử dụng bằng Google ML Kit.
- **Phân biệt NSX & HSD:** Thuật toán chấm điểm ngữ cảnh tự động loại trừ Ngày sản xuất (NSX/MFG) và ưu tiên Hạn sử dụng (HSD/EXP).
- **Xác nhận nhanh 1 chạm:** Kiểm tra bản nháp OCR, điều chỉnh nhanh số lượng, ngày hết hạn và nơi lưu trữ (Ngăn mát, Ngăn đông, Tủ khô).
- **Dashboard & Kho thực phẩm:** Thống kê trực quan số món sắp hết hạn, tìm kiếm và lọc nhanh theo trạng thái.
- **Nhắc nhở tự động:** Lên lịch thông báo cục bộ trước hạn sử dụng và điều hướng thẳng vào chi tiết món khi chạm.

## 2. Hướng dẫn cài đặt & Chạy dự án
```bash
# Bước 1: Kiểm tra môi trường Flutter (yêu cầu Flutter 3.38+ / Dart 3.11+)
flutter doctor

# Bước 2: Tải các thư viện phụ thuộc
flutter pub get

# Bước 3: Chạy bộ kiểm thử tự động (Unit & Widget tests)
flutter test

# Bước 4: Khởi chạy ứng dụng trên thiết bị thật hoặc Emulator
flutter run
```

## 3. Cấu trúc tài liệu & Quy tắc kỹ thuật (`docs/`)
Toàn bộ kiến trúc, quy tắc phát triển, hợp đồng dữ liệu và quy trình kiểm thử được lưu trữ tại thư mục `docs/`:
- `docs/architecture/`: Kiến trúc 3 tầng, sơ đồ phụ thuộc, lộ trình 6 giai đoạn, cài đặt môi trường và tech stack.
- `docs/core-rules/`: Quy tắc cho AI Agents, QA, BA, Local Data, DevOps, Flutter UI và Bảo mật.
- `docs/contracts/`: Interface Repository, Schema SQLite/Drift, Event/Navigation và tích hợp ML Kit/Notifications.
- `docs/domain/`: Domain Models, Từ điển thuật ngữ và Thuật toán chấm điểm OCR.
- `docs/processes/`: Vòng lặp hiệu chỉnh thực tế, quy trình thay đổi spec và thư viện prompt.

## 4. Kịch bản Demo nghiệm thu
1. **Trang chủ:** Xem tổng quan thống kê dữ liệu mẫu và nhấn nút **Quét** nổi bật ở thanh điều hướng.
2. **Quét & Xác nhận:** Chụp bao bì thực phẩm $\rightarrow$ kiểm tra dữ liệu OCR điền sẵn $\rightarrow$ nhấn **Lưu**.
3. **Quản lý kho:** Chuyển sang tab **Kho thực phẩm**, thử tìm kiếm và lọc theo trạng thái *Sắp hết hạn*.
4. **Chi tiết & Hoàn tất:** Mở chi tiết một món $\rightarrow$ nhấn **Đánh dấu đã dùng** để cập nhật kho và hủy nhắc nhở.
5. **Xử lý ngoại lệ:** Thử quét ảnh mờ/không có ngày để kiểm tra cơ chế yêu cầu nhập ngày thủ công an toàn.
