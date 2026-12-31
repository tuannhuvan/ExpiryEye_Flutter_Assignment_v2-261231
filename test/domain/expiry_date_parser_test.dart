import 'package:expiry_eye/features/scanner/domain/entities/ocr_draft_result.dart';
import 'package:expiry_eye/features/scanner/domain/services/expiry_date_parser.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fixtures/ocr_samples.dart';

void main() {
  const parser = ExpiryDateParser();
  final referenceDate = DateTime(2026, 5, 12);

  group('ExpiryDateParser - OCR Scoring Engine', () {
    test('ưu tiên HSD và loại trừ NSX khi có cả 2 mốc ngày', () {
      final result = parser.parse(
        rawText: OcrSamples.milkWithClearHsd,
        photoPath: '/tmp/milk.jpg',
        referenceDate: referenceDate,
      );

      expect(result.detectedExpiryDate, DateTime(2026, 5, 18));
      expect(result.confidence, 0.90);
      expect(result.needsManualDateEntry, isFalse);
      expect(result.detectedQuantity, 400.0);
      expect(result.detectedUnit, 'g');
      expect(result.detectedName, 'SỮA TƯƠI THANH TRÙNG');
    });

    test('xử lý chính xác NSX và HSD nằm liền nhau trên 1 dòng', () {
      final result = parser.parse(
        rawText: OcrSamples.cannedFoodOneLine,
        photoPath: '/tmp/can.jpg',
        referenceDate: referenceDate,
      );

      expect(result.detectedExpiryDate, DateTime(2028, 1, 1));
      expect(result.confidence, 0.90);
      expect(result.detectedQuantity, 185.0);
      expect(result.detectedUnit, 'g');
    });

    test('hỗ trợ định dạng DD-MM-YY và từ khóa BEST BEFORE', () {
      final result = parser.parse(
        rawText: OcrSamples.importedBestBefore,
        photoPath: '/tmp/oat.jpg',
        referenceDate: referenceDate,
      );

      expect(result.detectedExpiryDate, DateTime(2026, 8, 15));
      expect(result.confidence, 0.90);
      expect(result.detectedQuantity, 1.0);
      expect(result.detectedUnit, 'lít');
    });

    test('chuẩn hóa MM/YYYY về ngày cuối cùng của tháng (kể cả năm nhuận)', () {
      final result = parser.parse(
        rawText: OcrSamples.monthYearOnly,
        photoPath: '/tmp/yogurt.jpg',
        referenceDate: referenceDate,
      );

      // Năm 2028 là năm nhuận -> tháng 2 có 29 ngày
      expect(result.detectedExpiryDate, DateTime(2028, 2, 29));
      expect(result.confidence, 0.90);
      expect(result.detectedQuantity, 4.0);
      expect(result.detectedUnit, 'hộp');
    });

    test('tự sửa lỗi ký tự OCR phổ biến (O -> 0, I -> 1) trong vùng ngày', () {
      final result = parser.parse(
        rawText: OcrSamples.ocrTypoInDate,
        photoPath: '/tmp/strawberry.jpg',
        referenceDate: referenceDate,
      );

      expect(result.detectedExpiryDate, DateTime(2026, 5, 18));
      expect(result.confidence, 0.90);
    });

    test('áp dụng quy tắc 2 mốc ngày không từ khóa: chọn ngày lớn hơn (HSD > NSX)', () {
      final result = parser.parse(
        rawText: OcrSamples.twoDatesNoKeywords,
        photoPath: '/tmp/chicken.jpg',
        referenceDate: referenceDate,
      );

      expect(result.detectedExpiryDate, DateTime(2026, 5, 18));
      expect(result.confidence, 0.72);
      expect(result.needsVerification, isTrue);
      expect(result.needsManualDateEntry, isFalse);
    });

    test('hỗ trợ chuẩn ISO YYYY-MM-DD', () {
      final result = parser.parse(
        rawText: 'EXP: 2026-06-25',
        photoPath: '/tmp/iso.jpg',
        referenceDate: referenceDate,
      );

      expect(result.detectedExpiryDate, DateTime(2026, 6, 25));
      expect(result.confidence, 0.90);
    });

    test('BR-03: không tự đoán ngày khi ảnh mờ / không có thông tin ngày', () {
      final result = parser.parse(
        rawText: OcrSamples.blurryNoDate,
        photoPath: '/tmp/blur.jpg',
        referenceDate: referenceDate,
      );

      expect(result.detectedExpiryDate, isNull);
      expect(result.confidence, 0.0);
      expect(result.needsManualDateEntry, isTrue);
    });

    test('BR-03: từ chối ngày lịch không hợp lệ (31/02/2026)', () {
      final result = parser.parse(
        rawText: OcrSamples.invalidCalendarDate,
        photoPath: '/tmp/invalid.jpg',
        referenceDate: referenceDate,
      );

      expect(result.detectedExpiryDate, isNull);
      expect(result.confidence, 0.0);
      expect(result.needsManualDateEntry, isTrue);
    });

    test('loại trừ khi bao bì chỉ đọc được NSX (-100 điểm)', () {
      final result = parser.parse(
        rawText: OcrSamples.onlyMfgDate,
        photoPath: '/tmp/mfg.jpg',
        referenceDate: referenceDate,
      );

      expect(result.detectedExpiryDate, isNull);
      expect(result.confidence, 0.0);
      expect(result.needsManualDateEntry, isTrue);
    });

    test('chọn tên thực phẩm dựa trên bounding box lớn nhất ở nửa trên bao bì', () {
      final result = parser.parse(
        rawText: 'THÔNG TIN DINH DƯỠNG\nSỮA TƯƠI ÍT ĐƯỜNG\nHSD: 20/05/2026',
        photoPath: '/tmp/box.jpg',
        referenceDate: referenceDate,
        lines: const [
          OcrTextLine(text: 'THÔNG TIN DINH DƯỠNG', height: 14, top: 10),
          OcrTextLine(text: 'SỮA TƯƠI ÍT ĐƯỜNG', height: 42, top: 40),
          OcrTextLine(text: 'HSD: 20/05/2026', height: 22, top: 220),
        ],
      );

      expect(result.detectedName, 'SỮA TƯƠI ÍT ĐƯỜNG');
    });
  });
}
