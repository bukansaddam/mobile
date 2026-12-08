import 'package:akar/core/theme/bloc/theme_bloc.dart';
import 'package:akar/web_demo/bridge/web_demo_post_message_bridge.dart';
import 'package:akar/web_demo/session/web_demo_launch_options.dart';
import 'package:akar/web_demo/session/web_demo_session_controller.dart';
import 'package:akar/web_demo/shell/web_demo_scroll_behavior.dart';
import 'package:akar/web_demo/shell/web_demo_shell.dart';
import 'package:akar/web_demo/store/web_demo_session_store.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MountCounterChild extends StatefulWidget {
  const _MountCounterChild({required this.onInit});

  final VoidCallback onInit;

  @override
  State<_MountCounterChild> createState() => _MountCounterChildState();
}

class _MountCounterChildState extends State<_MountCounterChild> {
  @override
  void initState() {
    super.initState();
    widget.onInit();
  }

  @override
  Widget build(BuildContext context) {
    return const SizedBox.expand(
      child: Center(child: Text('Demo App Child')),
    );
  }
}

void main() {
  group('WebDemoPostMessageBridge.parseIncomingMessage', () {
    const expectedOrigin = 'https://demo.naradata.id';

    test('rejects mismatched origin', () {
      final result = WebDemoPostMessageBridge.parseIncomingMessage(
        origin: 'https://evil.example.com',
        expectedOrigin: expectedOrigin,
        data: const {'type': 'akar-demo:reset'},
      );

      expect(result, isNull);
    });

    test('rejects empty origin and opaque null origin', () {
      expect(
        WebDemoPostMessageBridge.parseIncomingMessage(
          origin: '',
          expectedOrigin: expectedOrigin,
          data: const {'type': 'akar-demo:reset'},
        ),
        isNull,
      );
      expect(
        WebDemoPostMessageBridge.parseIncomingMessage(
          origin: 'null',
          expectedOrigin: 'null',
          data: const {'type': 'akar-demo:reset'},
        ),
        isNull,
      );
    });

    test('rejects non-map or malformed payloads', () {
      expect(
        WebDemoPostMessageBridge.parseIncomingMessage(
          origin: expectedOrigin,
          expectedOrigin: expectedOrigin,
          data: null,
        ),
        isNull,
      );
      expect(
        WebDemoPostMessageBridge.parseIncomingMessage(
          origin: expectedOrigin,
          expectedOrigin: expectedOrigin,
          data: 'akar-demo:reset',
        ),
        isNull,
      );
      expect(
        WebDemoPostMessageBridge.parseIncomingMessage(
          origin: expectedOrigin,
          expectedOrigin: expectedOrigin,
          data: const {'type': 123},
        ),
        isNull,
      );
      expect(
        WebDemoPostMessageBridge.parseIncomingMessage(
          origin: expectedOrigin,
          expectedOrigin: expectedOrigin,
          data: const {'type': 'akar-demo:unknown'},
        ),
        isNull,
      );
      expect(
        WebDemoPostMessageBridge.parseIncomingMessage(
          origin: expectedOrigin,
          expectedOrigin: expectedOrigin,
          data: const {'type': 'akar-demo:set-role', 'role': 'admin'},
        ),
        isNull,
      );
      expect(
        WebDemoPostMessageBridge.parseIncomingMessage(
          origin: expectedOrigin,
          expectedOrigin: expectedOrigin,
          data: const {'type': 'akar-demo:set-theme', 'theme': 'neon'},
        ),
        isNull,
      );
      expect(
        WebDemoPostMessageBridge.parseIncomingMessage(
          origin: expectedOrigin,
          expectedOrigin: expectedOrigin,
          data: const {
            'type': 'akar-demo:navigate',
            'route': '../../etc/passwd',
          },
        ),
        isNull,
      );
    });

    test('accepts valid same-origin messages', () {
      final roleMsg = WebDemoPostMessageBridge.parseIncomingMessage(
        origin: expectedOrigin,
        expectedOrigin: expectedOrigin,
        data: const {'type': 'akar-demo:set-role', 'role': 'linmas'},
      );
      expect(roleMsg?.type, WebDemoBridgeMessageType.setRole);
      expect(roleMsg?.role, WebDemoRole.linmas);

      final themeMsg = WebDemoPostMessageBridge.parseIncomingMessage(
        origin: expectedOrigin,
        expectedOrigin: expectedOrigin,
        data: const {'type': 'akar-demo:set-theme', 'theme': 'dark'},
      );
      expect(themeMsg?.type, WebDemoBridgeMessageType.setTheme);
      expect(themeMsg?.themeMode, ThemeMode.dark);

      final navMsg = WebDemoPostMessageBridge.parseIncomingMessage(
        origin: expectedOrigin,
        expectedOrigin: expectedOrigin,
        data: const {'type': 'akar-demo:navigate', 'route': 'aduan'},
      );
      expect(navMsg?.type, WebDemoBridgeMessageType.navigate);
      expect(navMsg?.routeSlug, 'aduan');

      final resetMsg = WebDemoPostMessageBridge.parseIncomingMessage(
        origin: expectedOrigin,
        expectedOrigin: expectedOrigin,
        data: const {'type': 'akar-demo:reset'},
      );
      expect(resetMsg?.type, WebDemoBridgeMessageType.reset);
    });
  });

  group('WebDemoShell', () {
    late WebDemoSessionController controller;

    setUp(() {
      controller = WebDemoSessionController(
        navigateCallback: (_) {},
      );
    });

    tearDown(() {
      controller.dispose();
    });

    testWidgets(
      'in embed=false at 1280x900 starts with Portal Simulasi hidden and reveals it on tap alongside 390x844 bezel',
      (tester) async {
        tester.view.physicalSize = const Size(1280, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          WebDemoShell(
            controller: controller,
            options: const WebDemoLaunchOptions(embed: false, controls: true),
            child: const SizedBox.expand(
              child: Center(child: Text('Demo App Child')),
            ),
          ),
        );

        final bezelFinder = find.byKey(const ValueKey<String>('web_demo_bezel'));
        expect(bezelFinder, findsOneWidget);
        expect(tester.getSize(bezelFinder), const Size(390, 844));
        expect(find.text('Demo App Child'), findsOneWidget);
        expect(
          find.byKey(const ValueKey<String>('web_demo_portal_card')),
          findsNothing,
        );
        expect(
          find.byKey(const ValueKey<String>('web_demo_show_portal_button')),
          findsOneWidget,
        );

        await tester.tap(
          find.byKey(const ValueKey<String>('web_demo_show_portal_button')),
        );
        await tester.pumpAndSettle();

        expect(find.text('Masyarakat'), findsOneWidget);
        expect(find.text('Linmas'), findsOneWidget);
        expect(find.text('Terang'), findsOneWidget);
        expect(find.text('Gelap'), findsOneWidget);
        expect(find.text('Quick Jump'), findsOneWidget);
        expect(find.text('Reset Demo'), findsOneWidget);
        expect(
          find.byKey(const ValueKey<String>('web_demo_portal_card')),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'in embed=true, controls=false at 390x844 renders full-bleed with zero chrome',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          WebDemoShell(
            controller: controller,
            options: const WebDemoLaunchOptions(embed: true, controls: false),
            child: const SizedBox.expand(
              child: Center(child: Text('Demo App Child')),
            ),
          ),
        );

        expect(find.text('Demo App Child'), findsOneWidget);
        expect(find.text('Masyarakat'), findsNothing);
        expect(find.text('Linmas'), findsNothing);
        expect(find.text('Quick Jump'), findsNothing);
        expect(find.text('Reset Demo'), findsNothing);
        expect(
          find.byKey(const ValueKey<String>('web_demo_bezel')),
          findsNothing,
        );
      },
    );

    testWidgets(
      'clicking Reset Demo increments sessionGeneration and remounts child',
      (tester) async {
        tester.view.physicalSize = const Size(1280, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        var mountCount = 0;

        await tester.pumpWidget(
          WebDemoShell(
            controller: controller,
            options: const WebDemoLaunchOptions(embed: false, controls: true),
            child: _MountCounterChild(onInit: () => mountCount++),
          ),
        );

        expect(mountCount, 1);
        expect(controller.sessionGeneration, 0);

        await tester.tap(
          find.byKey(const ValueKey<String>('web_demo_show_portal_button')),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Reset Demo'));
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
        await tester.pumpAndSettle();

        expect(controller.sessionGeneration, 1);
        expect(mountCount, 2);
      },
    );

    testWidgets(
      'in embed=false at 390x844 renders compact collapsible top demo bar',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          WebDemoShell(
            controller: controller,
            options: const WebDemoLaunchOptions(embed: false, controls: true),
            child: const SizedBox.expand(
              child: Center(child: Text('Demo App Child')),
            ),
          ),
        );

        expect(find.text('Mode Simulasi (Masyarakat)'), findsOneWidget);
        expect(find.text('Demo App Child'), findsOneWidget);
        expect(
          find.byKey(const ValueKey<String>('web_demo_bezel')),
          findsNothing,
        );
        expect(find.text('Reset Demo'), findsNothing);

        await tester.tap(find.byIcon(Icons.expand_more_rounded));
        await tester.pumpAndSettle();

        expect(find.text('Masyarakat'), findsOneWidget);
        expect(find.text('Linmas'), findsOneWidget);
        expect(find.text('Reset Demo'), findsOneWidget);
      },
    );

    testWidgets(
      'remounting WebDemoShell via Reset Demo does not close singleton BLoCs',
      (tester) async {
        tester.view.physicalSize = const Size(1280, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        SharedPreferences.setMockInitialValues(<String, Object>{});
        final prefs = await SharedPreferences.getInstance();
        final themeBloc = ThemeBloc(sharedPreferences: prefs);
        addTearDown(themeBloc.close);

        await tester.pumpWidget(
          WebDemoShell(
            controller: controller,
            options: const WebDemoLaunchOptions(embed: false, controls: true),
            child: MultiBlocProvider(
              providers: [
                BlocProvider<ThemeBloc>.value(value: themeBloc),
              ],
              child: const SizedBox.expand(
                child: Center(child: Text('Demo App Child')),
              ),
            ),
          ),
        );

        expect(themeBloc.isClosed, isFalse);

        await tester.tap(
          find.byKey(const ValueKey<String>('web_demo_show_portal_button')),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Reset Demo'));
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
        await tester.pumpAndSettle();

        expect(controller.sessionGeneration, 1);
        expect(themeBloc.isClosed, isFalse);
      },
    );

    testWidgets(
      'embed mini pills, reset icon, and desktop scenario chips meet 48x48dp tap target',
      (tester) async {
        tester.view.physicalSize = const Size(1280, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          WebDemoShell(
            controller: controller,
            options: const WebDemoLaunchOptions(embed: false, controls: true),
            child: const SizedBox.expand(),
          ),
        );

        await tester.tap(
          find.byKey(const ValueKey<String>('web_demo_show_portal_button')),
        );
        await tester.pumpAndSettle();

        final chipSize = tester.getSize(
          find.ancestor(
            of: find.text('Aduan Saya'),
            matching: find.byType(InkWell),
          ).first,
        );
        expect(chipSize.width, greaterThanOrEqualTo(48));
        expect(chipSize.height, greaterThanOrEqualTo(48));

        await tester.pumpWidget(
          WebDemoShell(
            controller: controller,
            options: const WebDemoLaunchOptions(embed: true, controls: true),
            child: const SizedBox.expand(),
          ),
        );

        final miniPillSize = tester.getSize(
          find.ancestor(
            of: find.text('Masyarakat'),
            matching: find.byType(InkWell),
          ).first,
        );
        final embedResetSize = tester.getSize(
          find.ancestor(
            of: find.byIcon(Icons.refresh_rounded),
            matching: find.byType(InkWell),
          ).first,
        );
        expect(miniPillSize.width, greaterThanOrEqualTo(48));
        expect(miniPillSize.height, greaterThanOrEqualTo(48));
        expect(embedResetSize.width, greaterThanOrEqualTo(48));
        expect(embedResetSize.height, greaterThanOrEqualTo(48));
      },
    );

    testWidgets(
      'renders edge-to-edge Dynamic Island status bar, safe-area metrics, and hides scrollbars',
      (tester) async {
        tester.view.physicalSize = const Size(1280, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        EdgeInsets? observedPadding;

        await tester.pumpWidget(
          WebDemoShell(
            controller: controller,
            options: const WebDemoLaunchOptions(embed: false, controls: true),
            child: Builder(
              builder: (context) {
                observedPadding = WebDemoViewportMetrics.maybePaddingOf(
                  context,
                );
                return ListView(
                  children: const [
                    SizedBox(height: 1200, child: Text('Scrollable')),
                  ],
                );
              },
            ),
          ),
        );

        expect(
          find.byKey(const ValueKey<String>('web_demo_phone_status_bar')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('web_demo_dynamic_island')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('web_demo_home_indicator')),
          findsOneWidget,
        );
        expect(observedPadding, WebDemoViewportMetrics.defaultPhonePadding);
        expect(find.byType(Scrollbar), findsNothing);
        expect(find.byType(RawScrollbar), findsNothing);

        final scrollConfig = tester.widget<ScrollConfiguration>(
          find.byType(ScrollConfiguration).first,
        );
        expect(scrollConfig.behavior, isA<WebDemoScrollBehavior>());
      },
    );

    testWidgets(
      'Portal Simulasi starts hidden by default, animates open/closed, and does not scroll internally on Linmas',
      (tester) async {
        tester.view.physicalSize = const Size(1280, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          WebDemoShell(
            controller: controller,
            options: const WebDemoLaunchOptions(embed: false, controls: true),
            child: const SizedBox.expand(
              child: Center(child: Text('Demo App Child')),
            ),
          ),
        );

        final cardFinder = find.byKey(
          const ValueKey<String>('web_demo_portal_card'),
        );
        final showFinder = find.byKey(
          const ValueKey<String>('web_demo_show_portal_button'),
        );

        // Hidden by default; show button visible with >= 48x48dp tap target.
        expect(cardFinder, findsNothing);
        expect(showFinder, findsOneWidget);
        final showSize = tester.getSize(showFinder);
        expect(showSize.width, greaterThanOrEqualTo(48));
        expect(showSize.height, greaterThanOrEqualTo(48));

        // Tap show -> animates open.
        await tester.tap(showFinder);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 120));
        expect(cardFinder, findsOneWidget);
        await tester.pumpAndSettle();

        expect(showFinder, findsNothing);
        expect(
          find.descendant(
            of: cardFinder,
            matching: find.byType(SingleChildScrollView),
          ),
          findsNothing,
        );

        // Switch to Linmas (15 Quick Jump chips) and verify full card fits within bezel height.
        await tester.tap(find.text('Linmas'));
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
        await tester.pumpAndSettle();

        expect(find.text('Edit Profil'), findsOneWidget);
        final linmasCardSize = tester.getSize(cardFinder);
        expect(linmasCardSize.height, lessThanOrEqualTo(844));

        // Hide Portal Simulasi card -> animates closed.
        final hideFinder = find.byKey(
          const ValueKey<String>('web_demo_hide_portal_button'),
        );
        expect(hideFinder, findsOneWidget);
        final hideSize = tester.getSize(hideFinder);
        expect(hideSize.width, greaterThanOrEqualTo(48));
        expect(hideSize.height, greaterThanOrEqualTo(48));

        await tester.tap(hideFinder);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        expect(cardFinder, findsOneWidget);
        await tester.pumpAndSettle();

        expect(cardFinder, findsNothing);
        expect(showFinder, findsOneWidget);
      },
    );
  });
}
