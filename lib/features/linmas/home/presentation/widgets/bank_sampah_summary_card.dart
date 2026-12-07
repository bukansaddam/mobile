import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/core/widgets/app_network_image.dart';
import 'package:akar/features/auth/domain/entities/auth_entity.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

class BankSampahSummaryCard extends StatefulWidget {
  final UserEntity? user;
  final String? userName;
  final String? userPhone;
  final String? userPhotoUrl;
  final double totalBeratKg;
  final double totalNilaiRupiah;
  final VoidCallback? onTap;
  final VoidCallback? onAvatarTap;

  const BankSampahSummaryCard({
    super.key,
    this.user,
    this.userName,
    this.userPhone,
    this.userPhotoUrl,
    required this.totalBeratKg,
    required this.totalNilaiRupiah,
    this.onTap,
    this.onAvatarTap,
  });

  @override
  State<BankSampahSummaryCard> createState() => _BankSampahSummaryCardState();
}

class _BankSampahSummaryCardState extends State<BankSampahSummaryCard> {
  bool _isBalanceHidden = false;

  String _formatBerat(double kg) {
    if (kg % 1 == 0) {
      return '${kg.toInt()} Kg';
    }
    return '${kg.toStringAsFixed(1)} Kg';
  }

  String _formatRupiah(double rupiah) {
    if (_isBalanceHidden) {
      return '••••••••';
    }
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return formatter.format(rupiah);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final name = (widget.userName != null && widget.userName!.trim().isNotEmpty)
        ? widget.userName!.trim()
        : ((widget.user?.name != null && widget.user!.name!.trim().isNotEmpty)
              ? widget.user!.name!.trim()
              : 'Pengguna');

    final phoneNumber =
        (widget.userPhone != null && widget.userPhone!.trim().isNotEmpty)
        ? widget.userPhone!.trim()
        : ((widget.user?.phoneNumber != null &&
                  widget.user!.phoneNumber!.trim().isNotEmpty)
              ? widget.user!.phoneNumber!.trim()
              : '-');

    final photoUrl = widget.userPhotoUrl;

    const onCardPrimary = Colors.white;
    final onCardSecondary = Colors.white.withValues(alpha: 0.88);
    final onCardMuted = Colors.white.withValues(alpha: 0.78);
    final onCardDivider = Colors.white.withValues(alpha: 0.24);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(2.0),
      decoration: BoxDecoration(
        gradient: colors.goldBorderGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: colors.primary.withValues(alpha: 0.22),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(4.0),
        decoration: BoxDecoration(
          color: colors.background,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: colors.primaryGradient,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20.0, 20.0, 20.0, 8.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    GestureDetector(
                      onTap: widget.onAvatarTap,
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                          border: Border.all(
                            color: Colors.white,
                            width: 2,
                          ),
                        ),
                        child: ClipOval(
                          child: photoUrl != null && photoUrl.isNotEmpty
                              ? AppNetworkImage(
                                  imageUrl: photoUrl,
                                  width: 44,
                                  height: 44,
                                  fit: BoxFit.cover,
                                  errorIcon: AkarIconName.person,
                                  backgroundColor: colors.primaryLight,
                                )
                              : Container(
                                  color: colors.primaryLight,
                                  alignment: Alignment.center,
                                  child: AkarSvgIcon(
                                    AkarIconName.person,
                                    style: AkarIconStyle.bold,
                                    size: 24,
                                    color: colors.primaryDark,
                                    cutoutColor: colors.primaryLight,
                                  ),
                                ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: AppTextStyles.titleMedium.copyWith(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: onCardPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AkarSvgIcon(
                                AkarIconName.smartphone,
                                size: 13,
                                color: onCardSecondary,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  phoneNumber,
                                  style: AppTextStyles.bodySmall.copyWith(
                                    color: onCardSecondary,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                Text(
                  'Total Pendapatan Bank Sampah',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: onCardSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                const SizedBox(height: 4),

                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        _formatRupiah(widget.totalNilaiRupiah),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.headlineMedium.copyWith(
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          color: onCardPrimary,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _isBalanceHidden = !_isBalanceHidden;
                        });
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(4.0),
                        child: AkarSvgIcon(
                          _isBalanceHidden
                              ? AkarIconName.eyeOff
                              : AkarIconName.eye,
                          size: 20,
                          color: onCardMuted,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 6),

                Row(
                  children: [
                    AkarSvgIcon(
                      AkarIconName.recycle,
                      style: AkarIconStyle.bulk,
                      size: 14,
                      color: colors.warningBorder,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Total Sampah Disetor: ',
                      style: AppTextStyles.bodySmall.copyWith(
                        fontSize: 12,
                        color: onCardSecondary,
                      ),
                    ),
                    Flexible(
                      child: Text(
                        _formatBerat(widget.totalBeratKg),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodySmall.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: onCardPrimary,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),
                Divider(height: 1, color: onCardDivider),
                const SizedBox(height: 8),

                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: widget.onTap,
                    borderRadius: BorderRadius.circular(10),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 6,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Lihat Detail',
                            style: AppTextStyles.labelMedium.copyWith(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: onCardPrimary,
                            ),
                          ),
                          const AkarSvgIcon(
                            AkarIconName.chevronRight,
                            size: 16,
                            color: onCardPrimary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
