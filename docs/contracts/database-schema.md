# Lược đồ Cơ sở dữ liệu cục bộ (Database Schema)

Cơ sở dữ liệu sử dụng SQLite (khuyến nghị triển khai qua **Drift** để có type-safe queries và reactive streams).

## 1. Bảng `food_items` (Lưu trữ thực phẩm)
| Tên cột | Kiểu dữ liệu (SQLite) | Ràng buộc | Mô tả |
| :--- | :--- | :--- | :--- |
| `id` | `TEXT` | `PRIMARY KEY` | Mã định danh duy nhất (UUID v4). |
| `name` | `TEXT` | `NOT NULL` | Tên thực phẩm (ví dụ: "Dâu tây", "Sữa tươi"). |
| `photo_path` | `TEXT` | `NULLABLE` | Đường dẫn ảnh nhãn lưu trong sandbox ứng dụng. |
| `expiry_date` | `INTEGER` | `NOT NULL` | Timestamp (milliseconds) ngày hết hạn chuẩn hóa về `00:00:00`. |
| `quantity` | `REAL` | `NOT NULL DEFAULT 1.0` | Số lượng / khối lượng thực phẩm. |
| `unit` | `TEXT` | `NOT NULL DEFAULT 'món'` | Đơn vị tính (`hộp`, `g`, `kg`, `chai`, `vỉ`, `món`). |
| `storage_location` | `TEXT` | `NOT NULL` | Nơi bảo quản (`fridge`, `freezer`, `pantry`). |
| `status` | `TEXT` | `NOT NULL` | Trạng thái (`active`, `consumed`). *Lưu ý: trạng thái còn hạn/hết hạn tính động theo `expiry_date`.* |
| `created_at` | `INTEGER` | `NOT NULL` | Thời điểm tạo bản ghi (milliseconds). |
| `ocr_confidence` | `REAL` | `NOT NULL DEFAULT 0.0` | Độ tin cậy nhận diện OCR (`0.0` - `1.0`), `1.0` nếu nhập tay. |

## 2. Bảng `reminders` (Lịch nhắc nhở hết hạn)
| Tên cột | Kiểu dữ liệu (SQLite) | Ràng buộc | Mô tả |
| :--- | :--- | :--- | :--- |
| `id` | `TEXT` | `PRIMARY KEY` | Mã định danh nhắc nhở (UUID v4). |
| `food_item_id` | `TEXT` | `NOT NULL, FK -> food_items(id) ON DELETE CASCADE` | Liên kết tới thực phẩm cần nhắc. |
| `notify_at` | `INTEGER` | `NOT NULL` | Thời điểm dự kiến phát thông báo (milliseconds). |
| `sent_at` | `INTEGER` | `NULLABLE` | Thời điểm thực tế thông báo đã được kích hoạt (`NULL` nếu chưa gửi). |

## 3. Chỉ mục tối ưu truy vấn (Indexes)
```sql
CREATE INDEX idx_food_items_expiry ON food_items(status, expiry_date ASC);
CREATE INDEX idx_reminders_food_id ON reminders(food_item_id);
```
