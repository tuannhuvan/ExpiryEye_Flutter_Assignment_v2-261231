# Từ điển thuật ngữ dự án (Domain Glossary)

| Thuật ngữ | Viết tắt | Định nghĩa chuẩn trong ExpiryEye |
| :--- | :--- | :--- |
| **Hạn sử dụng** | `HSD` / `EXP` | Mốc thời gian cuối cùng thực phẩm đảm bảo an toàn để tiêu thụ. Là giá trị ưu tiên số 1 khi bóc tách OCR. |
| **Ngày sản xuất** | `NSX` / `MFG` | Ngày thực phẩm được đóng gói/sản xuất. Bộ lọc OCR phải nhận diện để **loại trừ**, tránh nhầm lẫn với HSD. |
| **Sử dụng tốt nhất trước** | `BB` / `Best-before` | Mốc thời gian thực phẩm giữ được chất lượng/hương vị tốt nhất. Vẫn được lưu làm `expiryDate` để nhắc người dùng. |
| **Hạn sau mở nắp** | `PAO` | Thời gian sử dụng tối đa sau khi đã mở bao bì (ví dụ: "Dùng trong 3 ngày sau khi mở nắp"). |
| **Bản nháp OCR** | `OcrDraftResult` | Kết quả thô sau khi chạy ML Kit và Regex Parser, chưa được lưu vào cơ sở dữ liệu cho đến khi người dùng xác nhận. |
| **Độ tin cậy OCR** | `ocrConfidence` | Chỉ số từ `0.0` đến `1.0` đánh giá mức độ chắc chắn của ngày HSD được trích xuất từ ảnh. |
| **Sửa một chạm** | `One-tap Edit` | Nguyên tắc thiết kế UI cho phép người dùng chỉnh ngày (+1 ngày, +3 ngày, +1 tuần), tăng giảm số lượng, đổi kho bằng 1 lần chạm thay vì gõ phím. |
| **Camera-first** | - | Triết lý trải nghiệm đặt nút mở Camera làm hành động trung tâm, giúp hoàn tất ghi nhận một món trong dưới 5 giây. |
