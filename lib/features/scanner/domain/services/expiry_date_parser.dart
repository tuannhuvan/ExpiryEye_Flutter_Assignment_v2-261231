import '../../../inventory/domain/entities/food_enums.dart';
import '../entities/ocr_draft_result.dart';

/// Ứng viên ngày tháng kèm ngữ cảnh và điểm số sau khi chấm điểm.
class DateCandidate {
  final DateTime date;
  final DateLabelType labelType;
  final int score;
  final int keywordScore;
  final String rawMatch;

  const DateCandidate({
    required this.date,
    required this.labelType,
    required this.score,
    required this.keywordScore,
    required this.rawMatch,
  });

  DateCandidate copyWith({int? score}) {
    return DateCandidate(
      date: date,
      labelType: labelType,
      score: score ?? this.score,
      keywordScore: keywordScore,
      rawMatch: rawMatch,
    );
  }
}

/// Pure Dart OCR Scoring Engine bám sát đặc tả `docs/domain/scoring-engine.md`.
/// Không phụ thuộc Flutter UI hay Plugin để chạy Unit Test nhanh và ổn định.
class ExpiryDateParser {
  const ExpiryDateParser();

  static const List<String> _expiryKeywords = [
    'HẠN SỬ DỤNG',
    'HAN SU DUNG',
    'BEST BEFORE',
    'USE BY',
    'EXPIRY',
    'HSD',
    'EXP',
    'SDT',
    'BB',
  ];

  static const List<String> _mfgKeywords = [
    'NGÀY SẢN XUẤT',
    'NGAY SAN XUAT',
    'PRODUCTION',
    'ĐÓNG GÓI',
    'DONG GOI',
    'NSX',
    'MFG',
    'PRD',
  ];

  static final RegExp _isoDateRegex = RegExp(
    r'(?<!\d)(\d{4})[\/\-\.](\d{1,2})[\/\-\.](\d{1,2})(?!\d)',
  );

  static final RegExp _dmyFullDateRegex = RegExp(
    r'(?<!\d)(\d{1,2})[\/\-\.](\d{1,2})[\/\-\.](\d{4})(?!\d)',
  );

  static final RegExp _dmyShortDateRegex = RegExp(
    r'(?<!\d)(\d{1,2})[\/\-\.](\d{1,2})[\/\-\.](\d{2})(?!\d)',
  );

  static final RegExp _monthYearRegex = RegExp(
    r'(?<![\d\/\-\.])(0?[1-9]|1[0-2])[\/\-\.](20\d{2})(?!\d)',
  );

  static final RegExp _quantityRegex = RegExp(
    r'(\d+(?:[.,]\d+)?)\s*(KG|ML|G|L|HỘP|HOP|GÓI|GOI|CHAI|LON|VỈ|VI)\b',
    caseSensitive: false,
  );

  static final RegExp _phoneOrBarcodeRegex = RegExp(r'\d{7,}');

  /// Phân tích chuỗi văn bản thô (và danh sách dòng kèm bounding box nếu có)
  /// thành bản nháp `OcrDraftResult`.
  OcrDraftResult parse({
    required String rawText,
    required String photoPath,
    List<OcrTextLine> lines = const [],
    DateTime? referenceDate,
  }) {
    final now = referenceDate ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final normalizedLines = _normalizeLines(rawText);
    final candidates = _extractAndScoreCandidates(
      normalizedLines,
      today: today,
    );

    DateTime? bestDate;
    double confidence = 0.0;

    if (candidates.isNotEmpty) {
      candidates.sort((a, b) {
        final scoreDiff = b.score.compareTo(a.score);
        if (scoreDiff != 0) return scoreDiff;
        return b.date.compareTo(a.date);
      });

      final top = candidates.first;
      if (top.score >= 60) {
        bestDate = top.date;
        confidence = 0.90;
      } else if (top.score >= 20) {
        bestDate = top.date;
        confidence = 0.72;
      } else {
        // BR-03: score < 20 -> Không tự đoán mò hạn sử dụng
        bestDate = null;
        confidence = 0.0;
      }
    }

    final quantityInfo = _extractQuantityAndUnit(rawText);
    final detectedName = _extractFoodName(rawText: rawText, lines: lines);

    return OcrDraftResult(
      photoPath: photoPath,
      detectedName: detectedName,
      detectedExpiryDate: bestDate,
      detectedQuantity: quantityInfo?.$1,
      detectedUnit: quantityInfo?.$2,
      confidence: confidence,
      rawText: rawText,
    );
  }

  /// Bước 1: Chuẩn hóa chữ hoa, khoảng trắng và sửa lỗi ký tự OCR trong vùng số.
  List<String> _normalizeLines(String rawText) {
    return rawText
        .split(RegExp(r'\r?\n'))
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .map((line) {
          final upper = line.toUpperCase().replaceAll(RegExp(r'\s+'), ' ');
          return _fixOcrNumericTypos(upper);
        })
        .toList();
  }

  /// Sửa các lỗi nhận diện ký tự phổ biến của OCR (O->0, I/L->1) ở vùng chứa số/ngày.
  String _fixOcrNumericTypos(String input) {
    // Sửa trong các token có chứa dấu ngăn cách ngày (/, -, .) và ít nhất 1 chữ số
    return input.replaceAllMapped(
      RegExp(r'\b[0-9OILB]+[\/\-\.][0-9OILB]+(?:[\/\-\.][0-9OILB]+)?\b'),
      (match) {
        final token = match.group(0)!;
        if (!RegExp(r'\d').hasMatch(token)) {
          return token;
        }
        return token
            .replaceAll('O', '0')
            .replaceAll('I', '1')
            .replaceAll('L', '1')
            .replaceAll('B', '8');
      },
    );
  }

  /// Bước 2 & 3: Trích xuất ứng viên ngày và chấm điểm ngữ cảnh.
  List<DateCandidate> _extractAndScoreCandidates(
    List<String> lines, {
    required DateTime today,
  }) {
    final candidates = <DateCandidate>[];

    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      final previousLine = i > 0 ? lines[i - 1] : '';
      final occupiedRanges = <(int, int)>[];

      void tryAddCandidate({
        required int start,
        required int end,
        required DateTime? date,
        required String rawMatch,
      }) {
        for (final range in occupiedRanges) {
          if (start < range.$2 && end > range.$1) {
            return;
          }
        }
        occupiedRanges.add((start, end));
        if (date == null) return;

        final contextWindow = _buildContextWindow(
          line: line,
          previousLine: previousLine,
          matchStart: start,
        );
        final scored = _scoreCandidate(
          date: date,
          contextWindow: contextWindow,
          rawMatch: rawMatch,
          today: today,
        );
        candidates.add(scored);
      }

      // 1. YYYY-MM-DD / YYYY/MM/DD
      for (final m in _isoDateRegex.allMatches(line)) {
        final year = int.tryParse(m.group(1)!);
        final month = int.tryParse(m.group(2)!);
        final day = int.tryParse(m.group(3)!);
        tryAddCandidate(
          start: m.start,
          end: m.end,
          date: _buildValidDate(year, month, day),
          rawMatch: m.group(0)!,
        );
      }

      // 2. DD/MM/YYYY
      for (final m in _dmyFullDateRegex.allMatches(line)) {
        final day = int.tryParse(m.group(1)!);
        final month = int.tryParse(m.group(2)!);
        final year = int.tryParse(m.group(3)!);
        tryAddCandidate(
          start: m.start,
          end: m.end,
          date: _buildValidDate(year, month, day),
          rawMatch: m.group(0)!,
        );
      }

      // 3. DD/MM/YY
      for (final m in _dmyShortDateRegex.allMatches(line)) {
        final day = int.tryParse(m.group(1)!);
        final month = int.tryParse(m.group(2)!);
        final shortYear = int.tryParse(m.group(3)!);
        final year = shortYear != null ? 2000 + shortYear : null;
        tryAddCandidate(
          start: m.start,
          end: m.end,
          date: _buildValidDate(year, month, day),
          rawMatch: m.group(0)!,
        );
      }

      // 4. MM/YYYY -> Chuẩn hóa về ngày cuối cùng của tháng
      for (final m in _monthYearRegex.allMatches(line)) {
        final month = int.tryParse(m.group(1)!);
        final year = int.tryParse(m.group(2)!);
        tryAddCandidate(
          start: m.start,
          end: m.end,
          date: _buildLastDayOfMonth(year, month),
          rawMatch: m.group(0)!,
        );
      }
    }

    // Quy tắc 2 mốc ngày trên cùng bao bì (scoring-engine.md):
    // Nếu tìm thấy đúng 2 ngày hợp lệ và không có từ khóa phân biệt rõ ràng,
    // ngày lớn hơn (date2 > date1) được cộng +30 điểm vì quy luật HSD > NSX.
    if (candidates.length == 2) {
      final first = candidates[0];
      final second = candidates[1];
      final noKeywordDistinction =
          first.keywordScore == 0 && second.keywordScore == 0;
      if (noKeywordDistinction && first.date != second.date) {
        if (second.date.isAfter(first.date)) {
          candidates[1] = second.copyWith(score: second.score + 30);
        } else {
          candidates[0] = first.copyWith(score: first.score + 30);
        }
      }
    }

    return candidates;
  }

  /// Lấy cửa sổ 25 ký tự ngay trước mốc ngày trên cùng dòng
  /// (hoặc dòng liền trước nếu ngày nằm đầu dòng).
  String _buildContextWindow({
    required String line,
    required String previousLine,
    required int matchStart,
  }) {
    final start = matchStart - 25 < 0 ? 0 : matchStart - 25;
    final sameLinePrefix = line.substring(start, matchStart).trim();
    if (sameLinePrefix.isNotEmpty) {
      return sameLinePrefix;
    }
    if (previousLine.isEmpty) return '';
    final prevStart =
        previousLine.length - 25 < 0 ? 0 : previousLine.length - 25;
    return previousLine.substring(prevStart).trim();
  }

  DateCandidate _scoreCandidate({
    required DateTime date,
    required String contextWindow,
    required String rawMatch,
    required DateTime today,
  }) {
    var score = 0;
    var keywordScore = 0;
    var labelType = DateLabelType.unknown;

    final hasExpiryKeyword = _containsAnyKeyword(
      contextWindow,
      _expiryKeywords,
    );
    final hasMfgKeyword = _containsAnyKeyword(contextWindow, _mfgKeywords);

    // Xử lý trường hợp cùng cửa sổ có cả NSX và HSD (ví dụ: "NSX 10/05 HSD: 18/05")
    // Lấy từ khóa nằm gần mốc ngày nhất.
    final lastExpIndex = _lastKeywordPosition(contextWindow, _expiryKeywords);
    final lastMfgIndex = _lastKeywordPosition(contextWindow, _mfgKeywords);

    if (hasExpiryKeyword && (!hasMfgKeyword || lastExpIndex > lastMfgIndex)) {
      keywordScore = 50;
      score += 50;
      labelType = contextWindow.contains('BEST BEFORE') ||
              contextWindow.contains('BB') ||
              contextWindow.contains('SDT')
          ? DateLabelType.bestBefore
          : DateLabelType.exp;
    } else if (hasMfgKeyword) {
      keywordScore = -100;
      score -= 100;
      labelType = DateLabelType.mfg;
    }

    // Chấm điểm hợp lý thời gian: [today - 7 ngày, today + 5 năm]
    final minReasonable = today.subtract(const Duration(days: 7));
    final maxReasonable = DateTime(today.year + 5, today.month, today.day);
    final oneYearAgo = DateTime(today.year - 1, today.month, today.day);

    if (!date.isBefore(minReasonable) && !date.isAfter(maxReasonable)) {
      score += 20;
    } else if (date.isBefore(oneYearAgo)) {
      score -= 40;
    }

    return DateCandidate(
      date: date,
      labelType: labelType,
      score: score,
      keywordScore: keywordScore,
      rawMatch: rawMatch,
    );
  }

  bool _containsAnyKeyword(String text, List<String> keywords) {
    return _lastKeywordPosition(text, keywords) >= 0;
  }

  int _lastKeywordPosition(String text, List<String> keywords) {
    var bestPos = -1;
    for (final kw in keywords) {
      final regex = RegExp(
        '(?<![A-ZÀ-Ỹ])${RegExp.escape(kw)}(?![A-ZÀ-Ỹ])',
      );
      for (final match in regex.allMatches(text)) {
        if (match.start > bestPos) {
          bestPos = match.start;
        }
      }
    }
    return bestPos;
  }

  /// Tạo đối tượng `DateTime` chuẩn hóa `00:00:00` và xác thực lịch thực tế
  /// (tránh ngày ảo như 31/02/2026).
  DateTime? _buildValidDate(int? year, int? month, int? day) {
    if (year == null || month == null || day == null) return null;
    if (year < 2000 || year > 2100) return null;
    if (month < 1 || month > 12) return null;
    if (day < 1 || day > 31) return null;

    final candidate = DateTime(year, month, day);
    if (candidate.year != year ||
        candidate.month != month ||
        candidate.day != day) {
      return null;
    }
    return candidate;
  }

  DateTime? _buildLastDayOfMonth(int? year, int? month) {
    if (year == null || month == null) return null;
    if (year < 2000 || year > 2100) return null;
    if (month < 1 || month > 12) return null;
    // Ngày 0 của tháng kế tiếp chính là ngày cuối cùng của tháng hiện tại.
    return DateTime(year, month + 1, 0);
  }

  /// Trích xuất khối lượng/định lượng gợi ý (`scoring-engine.md` mục 2).
  (double, String)? _extractQuantityAndUnit(String rawText) {
    final match = _quantityRegex.firstMatch(rawText);
    if (match == null) return null;

    final numStr = match.group(1)!.replaceAll(',', '.');
    final quantity = double.tryParse(numStr);
    if (quantity == null || quantity <= 0) return null;

    final rawUnit = match.group(2)!.toUpperCase();
    final normalizedUnit = switch (rawUnit) {
      'G' => 'g',
      'KG' => 'kg',
      'ML' => 'ml',
      'L' => 'lít',
      'HỘP' || 'HOP' => 'hộp',
      'GÓI' || 'GOI' => 'gói',
      'CHAI' => 'chai',
      'LON' => 'lon',
      'VỈ' || 'VI' => 'vỉ',
      _ => 'món',
    };
    return (quantity, normalizedUnit);
  }

  /// Trích xuất tên thực phẩm: ưu tiên dòng có bounding box lớn nhất ở nửa trên
  /// mà không chứa từ khóa ngày tháng, số điện thoại hoặc địa chỉ.
  String? _extractFoodName({
    required String rawText,
    required List<OcrTextLine> lines,
  }) {
    bool isNoiseLine(String text) {
      final trimmed = text.trim();
      if (trimmed.length < 2) return true;
      final upper = trimmed.toUpperCase();
      if (_containsAnyKeyword(upper, _expiryKeywords) ||
          _containsAnyKeyword(upper, _mfgKeywords)) {
        return true;
      }
      if (_phoneOrBarcodeRegex.hasMatch(trimmed)) return true;
      if (_dmyFullDateRegex.hasMatch(upper) ||
          _dmyShortDateRegex.hasMatch(upper) ||
          _isoDateRegex.hasMatch(upper) ||
          _monthYearRegex.hasMatch(upper)) {
        return true;
      }
      if (upper.contains('HOTLINE') ||
          upper.contains('ĐỊA CHỈ') ||
          upper.contains('DIA CHI') ||
          upper.contains('WWW.') ||
          upper.contains('HTTP') ||
          upper.startsWith('KL:') ||
          upper.startsWith('KLT:')) {
        return true;
      }
      // Bỏ qua dòng chỉ chứa số và ký tự đặc biệt
      if (!RegExp(r'[A-Za-zÀ-ỹ]').hasMatch(trimmed)) return true;
      return false;
    }

    if (lines.isNotEmpty) {
      final validLines =
          lines.where((line) => !isNoiseLine(line.text)).toList();
      if (validLines.isNotEmpty) {
        final maxBottom = lines
            .map((l) => l.top + l.height)
            .fold<double>(0.0, (a, b) => a > b ? a : b);
        final upperHalf = maxBottom > 0
            ? validLines.where((l) => l.top <= maxBottom * 0.55).toList()
            : validLines;
        final pool = upperHalf.isNotEmpty ? upperHalf : validLines;
        pool.sort((a, b) => b.height.compareTo(a.height));
        return pool.first.text.trim();
      }
    }

    final fallbackLines = rawText
        .split(RegExp(r'\r?\n'))
        .map((e) => e.trim())
        .where((e) => !isNoiseLine(e))
        .toList();
    return fallbackLines.isNotEmpty ? fallbackLines.first : null;
  }
}
