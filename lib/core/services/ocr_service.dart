import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import '../../features/scanner/domain/entities/ocr_draft_result.dart';
import '../../features/scanner/domain/services/expiry_date_parser.dart';
import '../../features/scanner/domain/services/i_ocr_service.dart';

/// Wrapper cho Google ML Kit Text Recognition (On-device, offline).
/// Tuân thủ `docs/contracts/third-party-integration.md`:
/// - Dùng `TextRecognitionScript.latin`.
/// - Duyệt `RecognizedText -> TextBlock -> TextLine` để giữ ngữ cảnh từng dòng.
/// - Bắt buộc gọi `textRecognizer.close()` trong `dispose()`.
class MlKitOcrService implements IOcrService {
  final TextRecognizer _textRecognizer;
  final ExpiryDateParser _parser;

  MlKitOcrService({
    TextRecognizer? textRecognizer,
    this._parser = const ExpiryDateParser(),
  }) : _textRecognizer =
            textRecognizer ?? TextRecognizer(script: TextRecognitionScript.latin);

  @override
  Future<OcrDraftResult> scanImage(String imagePath) async {
    try {
      final inputImage = InputImage.fromFilePath(imagePath);
      final recognizedText = await _textRecognizer.processImage(inputImage);

      final lines = <OcrTextLine>[];
      final buffer = StringBuffer();

      for (final block in recognizedText.blocks) {
        for (final line in block.lines) {
          final text = line.text.trim();
          if (text.isEmpty) continue;
          buffer.writeln(text);
          final box = line.boundingBox;
          lines.add(
            OcrTextLine(
              text: text,
              height: box.height,
              top: box.top,
            ),
          );
        }
      }

      final rawText = buffer.toString().trim();
      if (rawText.isEmpty) {
        return OcrDraftResult(
          photoPath: imagePath,
          confidence: 0.0,
          rawText: '',
        );
      }

      return _parser.parse(
        rawText: rawText,
        photoPath: imagePath,
        lines: lines,
      );
    } catch (_) {
      // Không crash app khi ảnh lỗi hoặc thiết bị không hỗ trợ ML Kit (QA rule #4).
      // Trả về bản nháp rỗng với confidence = 0.0 để chuyển sang nhập ngày thủ công.
      return OcrDraftResult(
        photoPath: imagePath,
        confidence: 0.0,
        rawText: '',
      );
    }
  }

  @override
  Future<void> dispose() async {
    await _textRecognizer.close();
  }
}
