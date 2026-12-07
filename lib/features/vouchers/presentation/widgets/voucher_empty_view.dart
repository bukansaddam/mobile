import 'package:material_ui/material_ui.dart';

import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/features/vouchers/domain/entities/voucher_status.dart';

class VoucherEmptyView extends StatelessWidget {
  final VoucherStatus status;

  const VoucherEmptyView({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    final AkarIconName icon;
    final String title;
    final String subtitle;

    switch (status) {
      case VoucherStatus.active:
        icon = AkarIconName.voucher;
        title = 'Belum Ada Voucher Aktif';
        subtitle =
            'Tukarkan 100 poin Anda di atas untuk mendapatkan kode voucher.';
        break;
      case VoucherStatus.used:
        icon = AkarIconName.clock;
        title = 'Belum Ada Voucher Terpakai';
        subtitle =
            'Voucher yang telah ditukarkan dan dipakai akan muncul di sini.';
        break;
      case VoucherStatus.expired:
        icon = AkarIconName.hourglass;
        title = 'Tidak Ada Voucher Kedaluwarsa';
        subtitle =
            'Semua voucher Anda masih dalam masa berlaku atau telah dipakai.';
        break;
    }

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colors.surfaceVariant,
                shape: BoxShape.circle,
              ),
              child: AkarSvgIcon(
                icon,
                style: AkarIconStyle.bulk,
                color: colors.textMuted,
                size: 36,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.5,
                color: colors.textSecondary,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
