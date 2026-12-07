import 'package:akar/core/routes/app_router.dart';
import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/core/widgets/app_page_bar.dart';
import 'package:akar/features/payment/presentation/models/payment_models.dart';
import 'package:akar/features/payment/presentation/state/payment_mock_store.dart';
import 'package:akar/features/payment/presentation/widgets/payment_transaction_card.dart';
import 'package:material_ui/material_ui.dart';

class PaymentHubPage extends StatefulWidget {
  const PaymentHubPage({super.key});

  @override
  State<PaymentHubPage> createState() => _PaymentHubPageState();
}

class _PaymentHubPageState extends State<PaymentHubPage> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  List<PaymentServiceConfig> get _filteredServices {
    final trimmed = _query.trim().toLowerCase();
    if (trimmed.isEmpty) return kPaymentServices;
    return kPaymentServices
        .where((service) => service.label.toLowerCase().contains(trimmed))
        .toList();
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() => _query = '');
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final services = _filteredServices;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: const AppPageBar(title: 'Layanan Pembayaran'),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _PaymentSearchField(
                controller: _searchController,
                focusNode: _searchFocusNode,
                query: _query,
                onChanged: (value) => setState(() => _query = value),
                onClear: _clearSearch,
              ),
              const SizedBox(height: 16),
              _PaymentServicesGridCard(
                services: services,
                onServiceTap: (service) =>
                    AppRouter.toPaymentService(context, service.id),
                onResetSearch: _clearSearch,
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'TRANSAKSI TERAKHIR',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.labelMedium.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: colors.textSecondary,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => AppRouter.toPaymentHistory(context),
                    style: TextButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      foregroundColor: colors.primaryDark,
                    ),
                    child: Text(
                      'Lihat Semua',
                      style: AppTextStyles.labelMedium.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: colors.primaryDark,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              ValueListenableBuilder<List<PaymentTransaction>>(
                valueListenable: PaymentMockStore.instance,
                builder: (context, transactions, _) {
                  if (transactions.isEmpty) {
                    return const _EmptyRecentTransactionsCard();
                  }
                  final recent = transactions.take(3).toList();
                  return Column(
                    children: [
                      for (int i = 0; i < recent.length; i++) ...[
                        PaymentTransactionCard(
                          transaction: recent[i],
                          onTap: () =>
                              AppRouter.toPaymentReceipt(context, recent[i]),
                        ),
                        if (i < recent.length - 1) const SizedBox(height: 10),
                      ],
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PaymentSearchField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final String query;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  const _PaymentSearchField({
    required this.controller,
    required this.focusNode,
    required this.query,
    required this.onChanged,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return TextField(
      controller: controller,
      focusNode: focusNode,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      style: AppTextStyles.bodyMedium.copyWith(color: colors.textPrimary),
      decoration: InputDecoration(
        hintText: 'Cari layanan pembayaran...',
        hintStyle: AppTextStyles.bodyMedium.copyWith(color: colors.textHint),
        filled: true,
        fillColor: colors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        prefixIcon: Padding(
          padding: const EdgeInsets.all(13),
          child: AkarSvgIcon(
            AkarIconName.search,
            color: colors.textHint,
            size: 22,
          ),
        ),
        suffixIcon: query.isNotEmpty
            ? IconButton(
                tooltip: 'Hapus pencarian',
                onPressed: onClear,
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
    );
  }
}

class _PaymentServicesGridCard extends StatelessWidget {
  final List<PaymentServiceConfig> services;
  final ValueChanged<PaymentServiceConfig> onServiceTap;
  final VoidCallback onResetSearch;

  const _PaymentServicesGridCard({
    required this.services,
    required this.onServiceTap,
    required this.onResetSearch,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 18, 12, 16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.border),
        boxShadow: [
          BoxShadow(
            color: colors.shadow,
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: services.isEmpty
          ? Padding(
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AkarSvgIcon(
                    AkarIconName.searchOff,
                    style: AkarIconStyle.bulk,
                    size: 36,
                    color: colors.textHint,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Layanan tidak ditemukan',
                    style: AppTextStyles.titleMedium.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Coba kata kunci lain seperti Pulsa, PLN, BPJS, atau PDAM.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: onResetSearch,
                    child: Text(
                      'Tampilkan Semua Layanan',
                      style: AppTextStyles.labelMedium.copyWith(
                        color: colors.primaryDark,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            )
          : LayoutBuilder(
              builder: (context, constraints) {
                final crossAxisCount = constraints.maxWidth < 300 ? 3 : 4;
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: services.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 14,
                    mainAxisExtent: 94,
                  ),
                  itemBuilder: (context, index) {
                    final service = services[index];
                    return _ServiceGridTile(
                      service: service,
                      onTap: () => onServiceTap(service),
                    );
                  },
                );
              },
            ),
    );
  }
}

class _ServiceGridTile extends StatelessWidget {
  final PaymentServiceConfig service;
  final VoidCallback onTap;

  const _ServiceGridTile({required this.service, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: service.badgeBackground(colors),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: AkarSvgIcon(
                  service.icon,
                  style: AkarIconStyle.bold,
                  color: service.iconColor(colors),
                  cutoutColor: service.badgeBackground(colors),
                  size: 22,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                service.label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: AppTextStyles.labelMedium.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  height: 1.2,
                  color: colors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyRecentTransactionsCard extends StatelessWidget {
  const _EmptyRecentTransactionsCard();

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AkarSvgIcon(
            AkarIconName.receipt,
            style: AkarIconStyle.bulk,
            size: 36,
            color: colors.textHint,
          ),
          const SizedBox(height: 8),
          Text(
            'Belum ada transaksi',
            style: AppTextStyles.titleMedium.copyWith(
              fontWeight: FontWeight.w600,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Transaksi pembayaran Anda akan muncul di sini.',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodySmall.copyWith(
              color: colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
