/// Dữ liệu một dòng văn bản đọc được từ OCR kèm kích thước tương đối (pure Dart).
class OcrTextLine {
  final String text;
  final double height;
  final double top;

  const OcrTextLine({
    required this.text,
    this.height = 0.0,
    this.top = 0.0,
  });
}

/// Kết quả bản nháp OCR trước khi người dùng xác nhận (`BR-02`).
class OcrDraftResult {
  final String photoPath;
  final String? detectedName;
  final DateTime? detectedExpiryDate;
  final double? detectedQuantity;
  final String? detectedUnit;
  final double confidence;
  final String rawText;

  const OcrDraftResult({
    required this.photoPath,
    this.detectedName,
    this.detectedExpiryDate,
    this.detectedQuantity,
    this.detectedUnit,
    required this.confidence,
    required this.rawText,
  });

  /// Theo BR-03: Nếu không đọc được ngày hoặc độ tin cậy < 0.70,
  /// bắt buộc người dùng chọn ngày thủ công.
  bool get needsManualDateEntry =>
      detectedExpiryDate == null || confidence < 0.70;

  /// Độ tin cậy trung bình (0.70 - 0.85): điền sẵn nhưng cảnh báo kiểm tra lại.
  bool get needsVerification =>
      detectedExpiryDate != null && confidence >= 0.70 && confidence < 0.85;
}
