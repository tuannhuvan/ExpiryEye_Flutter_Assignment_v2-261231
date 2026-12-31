import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/constants/app_tokens.dart';
import '../../../../core/providers/app_providers.dart';
import '../../../../core/widgets/food_item_card.dart';
import '../../../../core/widgets/state_view.dart';
import '../../domain/entities/food_enums.dart';
import '../../domain/entities/food_item.dart';

/// Màn hình 04: Kho thực phẩm (`InventoryPage`).
/// Tuân thủ `fe-rules.md` và `aq-rules.md`:
/// - Tìm kiếm theo tên, lọc theo trạng thái (`ChoiceChip`).
/// - Responsive `LayoutBuilder`: `< 600dp` ListView.builder, `>= 600dp` GridView.builder 2-4 cột.
class InventoryPage extends ConsumerStatefulWidget {
  final ExpiryStatus? initialFilter;

  const InventoryPage({
    super.key,
    this.initialFilter,
  });

  @override
  ConsumerState<InventoryPage> createState() => _InventoryPageState();
}

class _InventoryPageState extends ConsumerState<InventoryPage> {
  late final TextEditingController _searchController;
  ExpiryStatus? _selectedStatus;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.initialFilter;
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _handleMarkConsumed(FoodItem item) async {
    await ref.read(foodActionsControllerProvider).markAsConsumed(item.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Đã đánh dấu "${item.name}" là đã dùng.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filter = InventoryFilter(
      status: _selectedStatus,
      searchQuery: _searchQuery,
    );
    final foodsAsync = ref.watch(filteredFoodsProvider(filter));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kho thực phẩm'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppTokens.md,
              AppTokens.sm,
              AppTokens.md,
              AppTokens.xs,
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _searchQuery = value),
              decoration: InputDecoration(
                hintText: 'Tìm theo tên thực phẩm hoặc nơi bảo quản...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        tooltip: 'Xóa từ khóa tìm kiếm',
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                        icon: const Icon(Icons.clear_rounded),
                      )
                    : null,
              ),
            ),
          ),
          _StatusFilterBar(
            selectedStatus: _selectedStatus,
            onSelected: (status) => setState(() => _selectedStatus = status),
          ),
          Expanded(
            child: foodsAsync.when(
              loading: () => const LoadingStateView(
                label: 'Đang tải kho thực phẩm...',
              ),
              error: (_, _) => StateView(
                icon: Icons.error_outline_rounded,
                title: 'Lỗi tải danh sách',
                message: 'Không thể truy vấn dữ liệu kho thực phẩm.',
                isError: true,
                primaryActionLabel: 'Thử lại',
                onPrimaryAction: () =>
                    ref.invalidate(filteredFoodsProvider(filter)),
              ),
              data: (items) {
                if (items.isEmpty) {
                  final hasFilter =
                      _selectedStatus != null || _searchQuery.trim().isNotEmpty;
                  return StateView(
                    icon: Icons.inventory_2_outlined,
                    title: hasFilter
                        ? 'Không tìm thấy thực phẩm phù hợp'
                        : 'Kho thực phẩm đang trống',
                    message: hasFilter
                        ? 'Thử đổi bộ lọc trạng thái hoặc xóa từ khóa tìm kiếm.'
                        : 'Quét nhãn thực phẩm để bắt đầu theo dõi hạn sử dụng.',
                    primaryActionLabel: 'Quét nhãn ngay',
                    onPrimaryAction: () =>
                        Navigator.pushNamed(context, AppRoutes.scan),
                    secondaryActionLabel: hasFilter ? 'Xóa bộ lọc' : null,
                    onSecondaryAction: hasFilter
                        ? () {
                            _searchController.clear();
                            setState(() {
                              _selectedStatus = null;
                              _searchQuery = '';
                            });
                          }
                        : null,
                  );
                }

                return _ResponsiveFoodList(
                  items: items,
                  onTapItem: (id) => Navigator.pushNamed(
                    context,
                    AppRoutes.detail,
                    arguments: id,
                  ),
                  onMarkConsumed: _handleMarkConsumed,
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Quét nhãn thực phẩm',
        onPressed: () => Navigator.pushNamed(context, AppRoutes.scan),
        child: const Icon(Icons.qr_code_scanner_rounded),
      ),
    );
  }
}

class _StatusFilterBar extends StatelessWidget {
  final ExpiryStatus? selectedStatus;
  final ValueChanged<ExpiryStatus?> onSelected;

  const _StatusFilterBar({
    required this.selectedStatus,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final options = <(ExpiryStatus?, String)>[
      (null, 'Tất cả'),
      (ExpiryStatus.expiringSoon, ExpiryStatus.expiringSoon.displayName),
      (ExpiryStatus.fresh, ExpiryStatus.fresh.displayName),
      (ExpiryStatus.expired, ExpiryStatus.expired.displayName),
      (ExpiryStatus.consumed, ExpiryStatus.consumed.displayName),
    ];

    return SizedBox(
      height: 52,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppTokens.md),
        itemCount: options.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppTokens.xs),
        itemBuilder: (context, index) {
          final (status, label) = options[index];
          return ChoiceChip(
            label: Text(label),
            selected: selectedStatus == status,
            onSelected: (_) => onSelected(status),
          );
        },
      ),
    );
  }
}

class _ResponsiveFoodList extends StatelessWidget {
  final List<FoodItem> items;
  final ValueChanged<String> onTapItem;
  final ValueChanged<FoodItem> onMarkConsumed;

  const _ResponsiveFoodList({
    required this.items,
    required this.onTapItem,
    required this.onMarkConsumed,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = AppTokens.gridColumnCountForWidth(constraints.maxWidth);
        if (columns == 1) {
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(
              AppTokens.md,
              AppTokens.xs,
              AppTokens.md,
              88,
            ),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppTokens.xs),
            itemBuilder: (context, index) {
              final item = items[index];
              return FoodItemCard(
                item: item,
                onTap: () => onTapItem(item.id),
                onMarkConsumed: item.isConsumed
                    ? null
                    : () => onMarkConsumed(item),
              );
            },
          );
        }

        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(
            AppTokens.md,
            AppTokens.xs,
            AppTokens.md,
            88,
          ),
          itemCount: items.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: AppTokens.sm,
            mainAxisSpacing: AppTokens.sm,
            mainAxisExtent: 92,
          ),
          itemBuilder: (context, index) {
            final item = items[index];
            return FoodItemCard(
              item: item,
              onTap: () => onTapItem(item.id),
              onMarkConsumed: item.isConsumed
                  ? null
                  : () => onMarkConsumed(item),
            );
          },
        );
      },
    );
  }
}
