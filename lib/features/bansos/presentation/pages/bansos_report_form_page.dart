import 'package:akar/features/bansos/domain/entities/bansos_entities.dart';
import 'package:material_ui/material_ui.dart';

class BansosReportFormArgs {
  final BansosProgramEntity program;
  final BansosReceiptEntity? existingReceipt;
  final bool isResubmit;

  const BansosReportFormArgs({
    required this.program,
    this.existingReceipt,
    this.isResubmit = false,
  });
}

class BansosReportFormPage extends StatelessWidget {
  final BansosProgramEntity program;
  final BansosReceiptEntity? existingReceipt;
  final bool isResubmit;

  const BansosReportFormPage({
    super.key,
    required this.program,
    this.existingReceipt,
    this.isResubmit = false,
  });

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: SizedBox.shrink());
  }
}
