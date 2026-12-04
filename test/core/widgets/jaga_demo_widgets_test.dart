import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_theme.dart';
import 'package:akar/core/widgets/jaga_demo_widgets.dart';
import 'package:akar/features/masyarakat/complaint/presentation/pages/location_picker_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('JagaDemoWidgets', () {
    testWidgets(
      'JagaLocationField updates address & coordinates on pick and preserves existing value when cancelled',
      (tester) async {
        final controller = TextEditingController(text: 'Alamat Awal');
        addTearDown(controller.dispose);
        LatLng? coords = const LatLng(-6.2, 106.8);
        LocationPickerResult? nextResult = const LocationPickerResult(
          address: 'Jl. Merdeka No. 10',
          position: LatLng(-6.9175, 107.6191),
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: StatefulBuilder(
                builder: (context, setState) {
                  return Padding(
                    padding: const EdgeInsets.all(16),
                    child: JagaLocationField(
                      controller: controller,
                      coordinates: coords,
                      onLocationPicked: (result) {
                        setState(() {
                          coords = result.position;
                        });
                      },
                      locationPickerOverride: (
                        context, {
                        initialAddress,
                        initialPosition,
                      }) async => nextResult,
                    ),
                  );
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Pilih di Peta'));
        await tester.pumpAndSettle();

        expect(controller.text, 'Jl. Merdeka No. 10');
        expect(find.textContaining('-6.91750'), findsOneWidget);

        // Cancel next pick -> must keep existing text and coordinates
        nextResult = null;
        await tester.tap(find.text('Pilih di Peta'));
        await tester.pumpAndSettle();

        expect(controller.text, 'Jl. Merdeka No. 10');
        expect(find.textContaining('-6.91750'), findsOneWidget);
      },
    );

    testWidgets(
      'JagaPhotoPickerField picks photo, preserves on cancel, and clears on delete',
      (tester) async {
        String? photoPath;
        String? nextPicked = '/tmp/bukti_demo.jpg';

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: StatefulBuilder(
                builder: (context, setState) {
                  return Padding(
                    padding: const EdgeInsets.all(16),
                    child: JagaPhotoPickerField(
                      photoPath: photoPath,
                      onPhotoChanged: (path) => setState(() => photoPath = path),
                      pickPhotoOverride: (context, source) async => nextPicked,
                    ),
                  );
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Lampirkan Foto'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Galeri'));
        await tester.pumpAndSettle();

        expect(photoPath, '/tmp/bukti_demo.jpg');
        expect(find.text('Hapus Foto'), findsOneWidget);

        // Cancel subsequent pick -> keeps existing photo
        nextPicked = null;
        await tester.tap(find.text('Ganti Foto'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Kamera'));
        await tester.pumpAndSettle();

        expect(photoPath, '/tmp/bukti_demo.jpg');

        // Delete photo -> clears path
        await tester.tap(find.text('Hapus Foto'));
        await tester.pumpAndSettle();

        expect(photoPath, isNull);
        expect(find.text('Lampirkan Foto'), findsOneWidget);
      },
    );

    testWidgets(
      'JagaDetailSheet displays entries and Contoh badge when isSample is true',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: Builder(
                builder: (context) {
                  final colors = context.appColors;
                  return Center(
                    child: ElevatedButton(
                      onPressed: () => JagaDetailSheet.show(
                        context,
                        title: 'Detail Laporan Contoh',
                        badgeLabel: 'Diproses',
                        badgeForeground: colors.info,
                        badgeBackground: colors.infoLight,
                        isSample: true,
                        entries: const [
                          JagaDetailEntry(label: 'Sekolah', value: 'SDN 01'),
                          JagaDetailEntry(label: 'Lokasi', value: 'Kec. Coblong'),
                        ],
                      ),
                      child: const Text('Buka Detail'),
                    ),
                  );
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Buka Detail'));
        await tester.pumpAndSettle();

        expect(find.text('Detail Laporan Contoh'), findsOneWidget);
        expect(find.text('Contoh'), findsOneWidget);
        expect(find.text('Diproses'), findsOneWidget);
        expect(find.text('SDN 01'), findsOneWidget);
        expect(find.text('Kec. Coblong'), findsOneWidget);
      },
    );
  });
}
