import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/widgets/app_dialogs.dart';
import 'package:akar/features/vouchers/presentation/models/voucher_catalog_models.dart';
import 'package:material_ui/material_ui.dart';

/// Floating dialog konfirmasi penukaran poin ke voucher katalog terpilih.
class VoucherRedeemDialog extends StatefulWidget {
  final int currentPoints;
  final VoucherCatalogItem catalogItem;

  const VoucherRedeemDialog({
    super.key,
    required this.currentPoints,
    required this.catalogItem,
  });

  static Future<({bool confirmed, String notes})?> show(
    BuildContext context, {
    required int currentPoints,
    required VoucherCatalogItem catalogItem,
  }) {
    return AppDialogs.showCustom<({bool confirmed, String notes})?>(
      context,
      builder: (dialogContext) => VoucherRedeemDialog(
        currentPoints: currentPoints,
        catalogItem: catalogItem,
      ),
    );
  }

  @override
  State<VoucherRedeemDialog> createState() => _VoucherRedeemDialogState();
}

class _VoucherRedeemDialogState extends State<VoucherRedeemDialog> {
  late final TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    _notesController = TextEditingController();
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final remainingEstimate = widget.currentPoints - widget.catalogItem.pointsCost;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RosetteBadge(
            icon: Icons.redeem_rounded,
            badgeColor: colors.primaryLight,
            iconColor: colors.primary,
          ),
          const SizedBox(height: 16),
          Text(
            'Tukar Poin ke Voucher',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: colors.textPrimary,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            widget.catalogItem.title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: colors.surfaceVariant,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: colors.border),
            ),
            child: Column(
              children: [
                _SummaryInfoRow(
                  label: 'Poin saat ini',
                  value: '${widget.currentPoints} Poin',
                  colors: colors,
                ),
                const SizedBox(height: 8),
                _SummaryInfoRow(
                  label: 'Biaya penukaran',
                  value: '-${widget.catalogItem.pointsCost} Poin',
                  colors: colors,
                  valueColor: colors.error,
                ),
                Divider(height: 16, thickness: 1, color: colors.divider),
                _SummaryInfoRow(
                  label: 'Estimasi sisa poin',
                  value: '$remainingEstimate Poin',
                  colors: colors,
                  isBold: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _notesController,
            maxLength: 255,
            maxLines: 2,
            style: TextStyle(fontSize: 13, color: colors.textPrimary),
            decoration: InputDecoration(
              labelText: 'Catatan (opsional)',
              labelStyle: TextStyle(fontSize: 13, color: colors.textMuted),
              hintText: 'Tulis catatan penukaran (opsional)',
              hintStyle: TextStyle(fontSize: 12, color: colors.textHint),
              filled: true,
              fillColor: colors.surface,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: colors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: colors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: colors.primary, width: 1.5),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context, null),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 48),
                      foregroundColor: colors.textSecondary,
                      side: BorderSide(color: colors.border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Batal'),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () {
                      final notes = _notesController.text.trim();
                      Navigator.pop(context, (confirmed: true, notes: notes));
                    },
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 48),
                      backgroundColor: colors.primary,
                      foregroundColor: colors.onPrimary,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Tukar Sekarang',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryInfoRow extends StatelessWidget {
  final String label;
  final String value;
  final AppColorScheme colors;
  final Color? valueColor;
  final bool isBold;

  const _SummaryInfoRow({
    required this.label,
    required this.value,
    required this.colors,
    this.valueColor,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
              color: isBold ? colors.textPrimary : colors.textSecondary,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isBold ? FontWeight.w800 : FontWeight.w700,
            color: valueColor ?? colors.textPrimary,
          ),
        ),
      ],
    );
  }
}
