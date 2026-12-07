import 'package:akar/core/routes/app_router.dart';
import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/core/widgets/app_page_bar.dart';
import 'package:akar/features/payment/presentation/models/payment_models.dart';
import 'package:akar/features/payment/presentation/state/payment_mock_store.dart';
import 'package:akar/features/payment/presentation/widgets/payment_transaction_card.dart';
import 'package:material_ui/material_ui.dart';

class PaymentHistoryPage extends StatefulWidget {
  const PaymentHistoryPage({super.key});

  @override
  State<PaymentHistoryPage> createState() => _PaymentHistoryPageState();
}

class _PaymentHistoryPageState extends State<PaymentHistoryPage> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  String _query = '';
  PaymentTransactionStatus? _statusFilter;

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  List<PaymentTransaction> _applyFilter(List<PaymentTransaction> source) {
    final keyword = _query.trim().toLowerCase();
    return source.where((tx) {
      if (_statusFilter != null && tx.status != _statusFilter) {
        return false;
      }
      if (keyword.isEmpty) return true;
      return tx.title.toLowerCase().contains(keyword) ||
          tx.targetNumber.toLowerCase().contains(keyword) ||
          tx.referenceNo.toLowerCase().contains(keyword);
    }).toList();
  }

  void _resetFilters() {
    _searchController.clear();
    setState(() {
      _query = '';
      _statusFilter = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Scaffold(
      backgroundColor: colors.background,
      appBar: const AppPageBar(title: 'Riwayat Transaksi'),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: TextField(
                controller: _searchController,
                focusNode: _searchFocusNode,
                onChanged: (value) => setState(() => _query = value),
                textInputAction: TextInputAction.search,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: colors.textPrimary,
                ),
                decoration: InputDecoration(
                  hintText: 'Cari layanan, nomor tujuan, atau referensi...',
                  hintStyle: AppTextStyles.bodyMedium.copyWith(
                    color: colors.textHint,
                  ),
                  filled: true,
                  fillColor: colors.surface,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  prefixIcon: Padding(
                    padding: const EdgeInsets.all(13),
                    child: AkarSvgIcon(
                      AkarIconName.search,
                      color: colors.textHint,
                      size: 22,
                    ),
                  ),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          tooltip: 'Hapus pencarian',
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                          icon: AkarSvgIcon(
                            AkarIconName.close,
                            color: colors.textMuted,
                            size: 20,
                          ),
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: colors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: colors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: colors.primary, width: 1.4),
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 48,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: 4,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final options = <(String, PaymentTransactionStatus?)>[
                    ('Semua', null),
                    ('Sukses', PaymentTransactionStatus.sukses),
                    ('Diproses', PaymentTransactionStatus.diproses),
                    ('Gagal', PaymentTransactionStatus.gagal),
                  ];
                  final (label, status) = options[index];
                  final isSelected = _statusFilter == status;
                  return ChoiceChip(
                    label: Text(
                      label,
                      style: AppTextStyles.labelMedium.copyWith(
                        color: isSelected
                            ? colors.primaryDark
                            : colors.textSecondary,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                    selected: isSelected,
                    onSelected: (_) => setState(() => _statusFilter = status),
                    backgroundColor: colors.surface,
                    selectedColor: colors.primaryLight,
                    side: BorderSide(
                      color: isSelected ? colors.primary : colors.border,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ValueListenableBuilder<List<PaymentTransaction>>(
                valueListenable: PaymentMockStore.instance,
                builder: (context, transactions, _) {
                  final filtered = _applyFilter(transactions);
                  if (filtered.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AkarSvgIcon(
                              AkarIconName.receipt,
                              style: AkarIconStyle.bulk,
                              size: 44,
                              color: colors.textHint,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Transaksi tidak ditemukan',
                              style: AppTextStyles.titleMedium.copyWith(
                                fontWeight: FontWeight.w700,
                                color: colors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Belum ada transaksi yang sesuai filter saat ini.',
                              textAlign: TextAlign.center,
                              style: AppTextStyles.bodySmall.copyWith(
                                color: colors.textSecondary,
                              ),
                            ),
                            if (_query.isNotEmpty || _statusFilter != null) ...[
                              const SizedBox(height: 14),
                              TextButton(
                                onPressed: _resetFilters,
                                child: Text(
                                  'Reset Filter',
                                  style: AppTextStyles.labelLarge.copyWith(
                                    color: colors.primaryDark,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  }

                  return ListView.separated(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final tx = filtered[index];
                      return PaymentTransactionCard(
                        transaction: tx,
                        onTap: () => AppRouter.toPaymentReceipt(context, tx),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
