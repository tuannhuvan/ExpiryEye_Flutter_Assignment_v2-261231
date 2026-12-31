import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/constants/app_tokens.dart';
import '../../../../core/providers/app_providers.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../inventory/domain/entities/food_enums.dart';
import '../../../inventory/domain/entities/food_item.dart';
import '../../domain/entities/ocr_draft_result.dart';

/// Màn hình 03: Xác nhận OCR (`OcrConfirmPage`).
/// Tuân thủ BR-02 (Human-in-the-Loop), BR-03 (Cấm tự đoán mò HSD khi mờ nhãn)
/// và BR-04 (Hỗ trợ tính lại HSD theo Hạn sau mở nắp - PAO).
class OcrConfirmPage extends ConsumerStatefulWidget {
  final OcrDraftResult draft;

  const OcrConfirmPage({
    super.key,
    required this.draft,
  });

  @override
  ConsumerState<OcrConfirmPage> createState() => _OcrConfirmPageState();
}

class _OcrConfirmPageState extends ConsumerState<OcrConfirmPage> {
  static const List<String> _availableUnits = [
    'hộp',
    'g',
    'kg',
    'chai',
    'vỉ',
    'lon',
    'gói',
    'món',
  ];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;

  DateTime? _selectedExpiryDate;
  double _quantity = 1.0;
  String _unit = 'món';
  StorageLocation _storageLocation = StorageLocation.fridge;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.draft.detectedName ?? '',
    );
    // BR-03: Nếu needsManualDateEntry == true -> KHÔNG tự điền ngày mặc định
    _selectedExpiryDate = widget.draft.needsManualDateEntry
        ? null
        : widget.draft.detectedExpiryDate;
    _quantity = widget.draft.detectedQuantity ?? 1.0;
    final detectedUnit = widget.draft.detectedUnit;
    if (detectedUnit != null && _availableUnits.contains(detectedUnit)) {
      _unit = detectedUnit;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _applyQuickOffsetDays(int days) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final base = _selectedExpiryDate ?? today;
    setState(() {
      _selectedExpiryDate = base.add(Duration(days: days));
    });
  }

  void _applyPaoFromToday(int daysAfterOpening) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    setState(() {
      _selectedExpiryDate = today.add(Duration(days: daysAfterOpening));
    });
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final initial = _selectedExpiryDate ?? today.add(const Duration(days: 7));

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: today.subtract(const Duration(days: 365)),
      lastDate: DateTime(today.year + 10),
      helpText: 'Chọn hạn sử dụng (HSD)',
    );
    if (picked == null || !mounted) return;
    setState(() {
      _selectedExpiryDate = DateTime(picked.year, picked.month, picked.day);
    });
  }

  void _adjustQuantity(double delta) {
    setState(() {
      final step = (_unit == 'g' || _unit == 'ml') ? 50.0 : 1.0;
      final next = _quantity + (delta * step);
      if (next >= 1) {
        _quantity = next;
      }
    });
  }

  Future<void> _handleSave() async {
    if (_isSaving) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_selectedExpiryDate == null) return;

    setState(() => _isSaving = true);
    try {
      final now = DateTime.now();
      final item = FoodItem(
        id: const Uuid().v4(),
        name: _nameController.text.trim(),
        photoPath: widget.draft.photoPath.isEmpty ? null : widget.draft.photoPath,
        expiryDate: _selectedExpiryDate!,
        quantity: _quantity,
        unit: _unit,
        storageLocation: _storageLocation,
        createdAt: now,
        ocrConfidence:
            widget.draft.confidence > 0 ? widget.draft.confidence : 1.0,
      );

      await ref
          .read(foodActionsControllerProvider)
          .saveFoodAndScheduleReminder(item);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Đã lưu "${item.name}" vào kho và lên lịch nhắc hạn.'),
        ),
      );
      Navigator.popUntil(context, (route) => route.isFirst);
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Không thể lưu thực phẩm. Vui lòng thử lại.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final statusColors = context.statusColors;
    final canSave = _selectedExpiryDate != null && !_isSaving;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Xác nhận thông tin nhãn'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppTokens.md),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (widget.draft.photoPath.isNotEmpty)
                      _PhotoPreviewBanner(photoPath: widget.draft.photoPath),
                    if (widget.draft.needsManualDateEntry) ...[
                      const SizedBox(height: AppTokens.sm),
                      _OcrWarningBanner(
                        icon: Icons.warning_amber_rounded,
                        foreground: statusColors.expiringSoon,
                        background: statusColors.expiringSoonContainer,
                        title: 'Cần chọn ngày HSD thủ công',
                        message:
                            'Ảnh mờ hoặc không đọc rõ hạn sử dụng. Hệ thống không tự đoán ngày — vui lòng chọn HSD chính xác trước khi lưu.',
                      ),
                    ] else if (widget.draft.needsVerification) ...[
                      const SizedBox(height: AppTokens.sm),
                      _OcrWarningBanner(
                        icon: Icons.info_outline_rounded,
                        foreground: statusColors.expiringSoon,
                        background: statusColors.expiringSoonContainer,
                        title: 'Vui lòng kiểm tra lại ngày',
                        message:
                            'Độ tin cậy nhận diện trung bình (${(widget.draft.confidence * 100).round()}%). Hãy đối chiếu với nhãn thực tế.',
                      ),
                    ],
                    const SizedBox(height: AppTokens.md),
                    TextFormField(
                      controller: _nameController,
                      textInputAction: TextInputAction.done,
                      decoration: const InputDecoration(
                        labelText: 'Tên thực phẩm *',
                        hintText: 'Ví dụ: Sữa tươi thanh trùng, Dâu tây...',
                        prefixIcon: Icon(Icons.fastfood_outlined),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Vui lòng nhập tên thực phẩm';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppTokens.md),
                    Text(
                      'Hạn sử dụng (HSD) *',
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppTokens.xs),
                    _ExpiryDateField(
                      selectedDate: _selectedExpiryDate,
                      onTap: _pickDate,
                    ),
                    const SizedBox(height: AppTokens.xs),
                    Wrap(
                      spacing: AppTokens.xs,
                      runSpacing: AppTokens.xs,
                      children: [
                        ActionChip(
                          label: const Text('+3 ngày'),
                          onPressed: () => _applyQuickOffsetDays(3),
                        ),
                        ActionChip(
                          label: const Text('+7 ngày'),
                          onPressed: () => _applyQuickOffsetDays(7),
                        ),
                        ActionChip(
                          label: const Text('+1 tháng'),
                          onPressed: () => _applyQuickOffsetDays(30),
                        ),
                        ActionChip(
                          avatar: const Icon(Icons.lock_open_rounded, size: 16),
                          label: const Text('Mở nắp (3 ngày)'),
                          onPressed: () => _applyPaoFromToday(3),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppTokens.md),
                    Text(
                      'Số lượng & Đơn vị',
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppTokens.xs),
                    Row(
                      children: [
                        IconButton.filledTonal(
                          onPressed: () => _adjustQuantity(-1),
                          tooltip: 'Giảm số lượng',
                          icon: const Icon(Icons.remove_rounded),
                        ),
                        Expanded(
                          child: Center(
                            child: Text(
                              '${_quantity == _quantity.roundToDouble() ? _quantity.toInt() : _quantity.toStringAsFixed(1)} $_unit',
                              style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        IconButton.filledTonal(
                          onPressed: () => _adjustQuantity(1),
                          tooltip: 'Tăng số lượng',
                          icon: const Icon(Icons.add_rounded),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppTokens.xs),
                    Wrap(
                      spacing: AppTokens.xs,
                      runSpacing: AppTokens.xs,
                      children: _availableUnits.map((unitOption) {
                        return ChoiceChip(
                          label: Text(unitOption),
                          selected: _unit == unitOption,
                          onSelected: (_) => setState(() => _unit = unitOption),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: AppTokens.md),
                    Text(
                      'Nơi bảo quản',
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppTokens.xs),
                    Wrap(
                      spacing: AppTokens.xs,
                      runSpacing: AppTokens.xs,
                      children: StorageLocation.values.map((loc) {
                        return ChoiceChip(
                          label: Text(loc.displayName),
                          selected: _storageLocation == loc,
                          onSelected: (_) =>
                              setState(() => _storageLocation = loc),
                        );
                      }).toList(),
                    ),
                    if (widget.draft.rawText.isNotEmpty) ...[
                      const SizedBox(height: AppTokens.md),
                      ExpansionTile(
                        tilePadding: EdgeInsets.zero,
                        title: Text(
                          'Văn bản OCR đã đọc được',
                          style: textTheme.labelLarge?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        children: [
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(AppTokens.sm),
                            decoration: BoxDecoration(
                              color: colorScheme.surfaceContainerHighest,
                              borderRadius:
                                  BorderRadius.circular(AppTokens.radiusCard),
                            ),
                            child: Text(
                              widget.draft.rawText,
                              style: textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: AppTokens.lg),
                    FilledButton.icon(
                      onPressed: canSave ? _handleSave : null,
                      icon: _isSaving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.check_rounded),
                      label: Text(
                        _selectedExpiryDate == null
                            ? 'Chọn ngày HSD để lưu'
                            : 'Lưu vào kho thực phẩm',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PhotoPreviewBanner extends StatelessWidget {
  final String photoPath;

  const _PhotoPreviewBanner({required this.photoPath});

  @override
  Widget build(BuildContext context) {
    final file = File(photoPath);
    if (!file.existsSync()) return const SizedBox.shrink();

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppTokens.radiusCard),
      child: SizedBox(
        height: 180,
        width: double.infinity,
        child: Image.file(file, fit: BoxFit.cover),
      ),
    );
  }
}

class _OcrWarningBanner extends StatelessWidget {
  final IconData icon;
  final Color foreground;
  final Color background;
  final String title;
  final String message;

  const _OcrWarningBanner({
    required this.icon,
    required this.foreground,
    required this.background,
    required this.title,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(AppTokens.sm),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: foreground),
          const SizedBox(width: AppTokens.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textTheme.titleSmall?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppTokens.xxs),
                Text(
                  message,
                  style: textTheme.bodySmall?.copyWith(color: foreground),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ExpiryDateField extends StatelessWidget {
  final DateTime? selectedDate;
  final VoidCallback onTap;

  const _ExpiryDateField({
    required this.selectedDate,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final hasDate = selectedDate != null;
    final label = hasDate
        ? DateFormat('dd/MM/yyyy').format(selectedDate!)
        : 'Chạm để chọn ngày hết hạn';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTokens.radiusCard),
      child: Container(
        constraints: const BoxConstraints(minHeight: AppTokens.minTouchTarget),
        padding: const EdgeInsets.symmetric(
          horizontal: AppTokens.md,
          vertical: AppTokens.sm,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppTokens.radiusCard),
          border: Border.all(
            color: hasDate ? colorScheme.primary : colorScheme.error,
            width: hasDate ? 1.2 : 1.5,
          ),
          color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
        ),
        child: Row(
          children: [
            Icon(
              Icons.calendar_today_rounded,
              color: hasDate ? colorScheme.primary : colorScheme.error,
            ),
            const SizedBox(width: AppTokens.sm),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodyLarge?.copyWith(
                  fontWeight: hasDate ? FontWeight.w600 : FontWeight.w500,
                  color: hasDate
                      ? colorScheme.onSurface
                      : colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            Icon(
              Icons.edit_calendar_outlined,
              color: colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}
