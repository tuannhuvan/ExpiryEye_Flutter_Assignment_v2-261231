/// Bộ mẫu văn bản OCR phục vụ kiểm thử hồi quy (`docs/processes/feedback-loop.md`).
abstract final class OcrSamples {
  static const String milkWithClearHsd = '''
SỮA TƯƠI THANH TRÙNG
KL: 400 g
NSX: 10/05/2026
HSD: 18/05/2026
Hotline: 1900123456
''';

  static const String cannedFoodOneLine = '''
CÁ NGỪ NGÂM DẦU
KLT: 185 g
NSX 01/01/2026 HSD 01/01/2028
''';

  static const String importedBestBefore = '''
ORGANIC OAT MILK
1 L
BEST BEFORE: 15-08-26
''';

  static const String monthYearOnly = '''
SỮA CHUA KHÔNG ĐƯỜNG
4 HỘP
EXP: 02/2028
''';

  static const String ocrTypoInDate = '''
DÂU TÂY ĐÀ LẠT
HSD: I8/O5/2O26
''';

  static const String twoDatesNoKeywords = '''
THỊT GÀ ĐÓNG KHAY
500 g
10/05/2026
18/05/2026
''';

  static const String blurryNoDate = '''
SẢN PHẨM THỰC PHẨM
BẢO QUẢN NGĂN MÁT 2-4 ĐỘ C
''';

  static const String invalidCalendarDate = '''
HSD: 31/02/2026
''';

  static const String onlyMfgDate = '''
SỮA HẠT
NSX: 01/05/2026
''';
}
