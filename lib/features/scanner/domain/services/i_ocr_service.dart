import '../entities/ocr_draft_result.dart';

/// Hợp đồng Nhận diện nhãn tại tầng Domain (`docs/contracts/api-contract.md`).
abstract interface class IOcrService {
  /// Quét văn bản từ đường dẫn ảnh cục bộ và trả về bản nháp đã phân tích.
  Future<OcrDraftResult> scanImage(String imagePath);

  /// Giải phóng tài nguyên native recognizer.
  Future<void> dispose();
}
