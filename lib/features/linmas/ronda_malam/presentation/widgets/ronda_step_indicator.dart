import 'package:material_ui/material_ui.dart';
import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/features/linmas/ronda_malam/core/constants/ronda_constants.dart';

class RondaStepIndicator extends StatelessWidget {
  final int currentStep;

  const RondaStepIndicator({super.key, required this.currentStep});

  AkarIconName _getStepIcon(int step) {
    switch (step) {
      case 0:
        return AkarIconName.delete;
      case 1:
        return AkarIconName.shield;
      case 2:
        return AkarIconName.sprout;
      case 3:
      default:
        return AkarIconName.edit;
    }
  }

  String _getStepDescription(int step) {
    switch (step) {
      case 0:
        return 'Step 1 dari 4: Evaluasi kebersihan, penumpukan sampah & pengolahan limbah.';
      case 1:
        return 'Step 2 dari 4: Identifikasi situasi ketertiban & potensi ancaman keamanan.';
      case 2:
        return 'Step 3 dari 4: Pemantauan kondisi fasilitas umum, saluran air & lingkungan sekitar.';
      case 3:
      default:
        return 'Step 4 dari 4: Catatan temuan khusus & pengiriman laporan harian.';
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: colors.primary,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colors.onPrimary.withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                ),
                child: AkarSvgIcon(
                  _getStepIcon(currentStep),
                  style: AkarIconStyle.bold,
                  color: colors.onPrimary,
                  cutoutColor: colors.primary,
                  size: 28,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Form Laporan Harian (${currentStep + 1}/${RondaConstants.totalSteps})',
                      style: TextStyle(
                        color: colors.onPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _getStepDescription(currentStep),
                      style: TextStyle(
                        color: colors.onPrimary,
                        fontSize: 11,
                        height: 1.25,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: (currentStep + 1) / RondaConstants.totalSteps,
            minHeight: 6,
            backgroundColor: colors.border,
            valueColor: AlwaysStoppedAnimation<Color>(colors.primary),
          ),
        ),
        const SizedBox(height: 12),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(RondaConstants.totalSteps, (index) {
            final isActive = index == currentStep;
            final isCompleted = index < currentStep;

            return Expanded(
              child: Container(
                margin: EdgeInsets.only(right: index < 3 ? 6.0 : 0.0),
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                decoration: BoxDecoration(
                  color: isActive
                      ? colors.primary
                      : (isCompleted
                            ? colors.primary.withValues(alpha: 0.15)
                            : colors.surface),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isActive
                        ? colors.primary
                        : (isCompleted
                              ? colors.primary.withValues(alpha: 0.4)
                              : colors.borderStrong),
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      '${index + 1}',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: isActive
                            ? colors.onPrimary
                            : (isCompleted ? colors.primary : colors.textMuted),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      RondaConstants.stepTitles[index],
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: isActive
                            ? FontWeight.bold
                            : FontWeight.w500,
                        color: isActive
                            ? colors.onPrimary
                            : (isCompleted ? colors.primary : colors.textMuted),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}
