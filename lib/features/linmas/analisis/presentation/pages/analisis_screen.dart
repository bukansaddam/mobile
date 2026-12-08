import 'package:akar/features/linmas/analisis/presentation/widgets/bank_sampah_analisis_card.dart';
import 'package:akar/features/linmas/analisis/presentation/widgets/mijel_analisis_card.dart';
import 'package:akar/features/linmas/bank_sampah/presentation/bloc/bank_sampah_bloc/bank_sampah_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/widgets/app_page_bar.dart';
import 'package:akar/features/linmas/activation/presentation/bloc/activation_bloc/activation_bloc.dart';
import 'package:akar/features/linmas/analisis/presentation/bloc/analisis_bloc/analisis_bloc.dart';
import 'package:akar/features/linmas/analisis/presentation/widgets/analisis_metric_cards.dart';
import 'package:akar/features/linmas/analisis/presentation/widgets/category_distribution_chart.dart';

class AnalisisScreen extends StatelessWidget {
  final ValueChanged<int>? onNavigateToTab;
  final bool showAppBar;

  const AnalisisScreen({
    super.key,
    this.onNavigateToTab,
    this.showAppBar = false,
  });

  void _navigateToPenugasan(BuildContext context) {
    if (onNavigateToTab != null) {
      onNavigateToTab!(2);
      return;
    }
    if (showAppBar) {
      Navigator.of(context).pop<int>(2);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ActivationBloc, ActivationState>(
      listener: (context, activationState) {
        context.read<AnalisisBloc>().add(
          UpdateAnalisisActivitiesEvent(activationState.activities),
        );
      },
      builder: (context, activationState) {
        return BlocBuilder<AnalisisBloc, AnalisisState>(
          builder: (context, analisisState) {
            final colors = context.appColors;
            return Scaffold(
              backgroundColor: colors.background,
              appBar: showAppBar ? const AppPageBar(title: 'Analisis') : null,
              body: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 30),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AnalisisSummaryChartCard(
                      totalTasks: analisisState.totalTasks,
                      totalAgendas: analisisState.totalAgendas,
                      totalReports: analisisState.totalReports,
                      onStatusCardTap: (status) {
                        context.read<ActivationBloc>().add(
                          SetActivationStatusFilterEvent(status),
                        );
                        _navigateToPenugasan(context);
                      },
                    ),
                    const SizedBox(height: 20),

                    CategoryDistributionChartCard(
                      categoryData: analisisState.categoryDistribution,
                      onCategoryTap: (category) {
                        context.read<ActivationBloc>().add(
                          SetActivationCategoryFilterEvent(category),
                        );
                        _navigateToPenugasan(context);
                      },
                    ),
                    const SizedBox(height: 20),

                    const MijelAnalisisCard(),
                    const SizedBox(height: 20),

                    BlocBuilder<BankSampahBloc, BankSampahState>(
                      builder: (context, bankState) {
                        return BankSampahAnalisisCard(
                          reports: context.read<BankSampahBloc>().listReports,
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
