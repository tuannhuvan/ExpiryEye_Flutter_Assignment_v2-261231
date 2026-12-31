# Thuật toán bóc tách & Chấm điểm OCR (OCR Scoring Engine)

Tài liệu đặc tả logic thuần Dart để trích xuất đúng **Hạn sử dụng (HSD)** từ chuỗi văn bản đa dòng của Google ML Kit, tránh nhầm lẫn với **Ngày sản xuất (NSX)** hoặc **Khối lượng**.

## 1. Quy trình xử lý 4 bước
1. **Tiền xử lý văn bản (Normalization):**
   - Chuyển toàn bộ chữ về chữ hoa (`toUpperCase()`), chuẩn hóa khoảng trắng thừa và sửa các lỗi nhận diện ký tự phổ biến của OCR ở vùng số (ví dụ: chữ `O` $\rightarrow$ `0`, chữ `I`/`l` $\rightarrow$ `1`).
2. **Trích xuất ứng viên ngày (Date Candidate Extraction):**
   - Quét bằng biểu thức chính quy (Regex) hỗ trợ các định dạng phổ biến tại Việt Nam và quốc tế:
     - `DD/MM/YYYY`, `DD-MM-YYYY`, `DD.MM.YYYY` (ví dụ: `18/05/2026`)
     - `DD/MM/YY`, `DD-MM-YY` (ví dụ: `18/05/26` $\rightarrow$ chuẩn hóa năm `2026`)
     - `YYYY-MM-DD`, `YYYY/MM/DD` (chuẩn ISO)
     - `MM/YYYY` (ví dụ: `05/2026` $\rightarrow$ chuẩn hóa về ngày cuối cùng của tháng `31/05/2026`)
3. **Chấm điểm ngữ cảnh (Contextual Scoring):**
   Với mỗi ứng viên ngày hợp lệ tìm được, kiểm tra chuỗi ký tự nằm cùng dòng hoặc ngay phía trước nó (cửa sổ 25 ký tự) để tính điểm `score`:
   - **Cộng điểm mạnh (`+50` điểm):** Xuất hiện từ khóa chỉ hạn dùng: `HSD`, `HẠN SỬ DỤNG`, `HAN SU DUNG`, `EXP`, `EXPIRY`, `USE BY`, `BEST BEFORE`, `BB`, `SDT` (Sử dụng tốt nhất trước).
   - **Trừ điểm loại trừ (`-100` điểm):** Xuất hiện từ khóa chỉ ngày sản xuất: `NSX`, `NGÀY SẢN XUẤT`, `NGAY SAN XUAT`, `MFG`, `PRD`, `PRODUCTION`.
   - **Cộng điểm hợp lý thời gian (`+20` điểm):** Ngày ứng viên nằm trong khoảng từ `today - 7 ngày` đến `today + 5 năm`. Nếu ngày nằm quá xa trong quá khứ (`< today - 1 năm`) $\rightarrow$ trừ `-40` điểm (rất có thể là NSX bị thiếu nhãn).
   - **Quy tắc 2 mốc ngày trên cùng bao bì:** Nếu tìm thấy đúng 2 ngày hợp lệ và không có từ khóa phân biệt rõ ràng, ngày lớn hơn (`date2 > date1`) được cộng `+30` điểm vì quy luật `HSD > NSX`.
4. **Tính độ tin cậy (`ocrConfidence`) & Quyết định:**
   - Chọn ứng viên có `score` cao nhất.
   - Quy đổi điểm sang `ocrConfidence` (`0.0` $\rightarrow$ `1.0`):
     - Nếu `score >= 60`: `confidence = 0.90` (Tự động điền vào form xác nhận).
     - Nếu `20 <= score < 60`: `confidence = 0.72` (Điền vào form nhưng gắn badge vàng "Vui lòng kiểm tra lại ngày").
     - Nếu `score < 20` hoặc không có ngày hợp lệ: `detectedExpiryDate = null`, `confidence = 0.0` (Bắt buộc người dùng chọn ngày thủ công).

## 2. Trích xuất tên thực phẩm & Khối lượng gợi ý
- **Khối lượng/Định lượng:** Quét Regex `(\d+(?:[.,]\d+)?)\s*(G|KG|ML|L|HỘP|GÓI|CHAI|LON|VỈ)` (ví dụ: `KL: 400 g` $\rightarrow$ `quantity = 400`, `unit = 'g'`).
- **Tên thực phẩm:** Lấy dòng văn bản có kích thước bounding box lớn nhất ở nửa trên bao bì mà không chứa từ khóa ngày tháng, số điện thoại, hoặc địa chỉ.
