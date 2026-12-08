import 'dart:async';

import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/theme/app_theme.dart';
import 'package:akar/core/theme/web_demo_portal_colors.dart';
import 'package:akar/web_demo/bridge/web_demo_post_message_bridge.dart';
import 'package:akar/web_demo/session/web_demo_launch_options.dart';
import 'package:akar/web_demo/session/web_demo_session_controller.dart';
import 'package:akar/web_demo/shell/web_demo_scroll_behavior.dart';
import 'package:akar/web_demo/store/web_demo_session_store.dart';
import 'package:material_ui/material_ui.dart';

/// Supplies simulated mobile safe-area insets (top Dynamic Island + bottom home
/// indicator) to descendants inside the Web Demo phone viewport.
class WebDemoViewportMetrics extends InheritedWidget {
  const WebDemoViewportMetrics({
    super.key,
    required this.safeAreaPadding,
    required super.child,
  });

  static const EdgeInsets defaultPhonePadding = EdgeInsets.only(
    top: _PhoneStatusBar.height,
    bottom: 20,
  );

  final EdgeInsets safeAreaPadding;

  static EdgeInsets? maybePaddingOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<WebDemoViewportMetrics>()
        ?.safeAreaPadding;
  }

  @override
  bool updateShouldNotify(WebDemoViewportMetrics oldWidget) =>
      safeAreaPadding != oldWidget.safeAreaPadding;
}

class _QuickJumpItem {
  const _QuickJumpItem({required this.slug, required this.label});

  final String slug;
  final String label;
}

const List<_QuickJumpItem> _masyarakatScenarios = <_QuickJumpItem>[
  _QuickJumpItem(slug: 'aduan', label: 'Aduan Saya'),
  _QuickJumpItem(slug: 'bansos', label: 'Lapor Bansos'),
  _QuickJumpItem(slug: 'daftar-linmas', label: 'Daftar Linmas'),
  _QuickJumpItem(slug: 'payment', label: 'Pembayaran'),
  _QuickJumpItem(slug: 'ai-chat', label: 'Asisten AI'),
  _QuickJumpItem(slug: 'notifikasi', label: 'Notifikasi'),
  _QuickJumpItem(slug: 'profil', label: 'Edit Profil'),
];

const List<_QuickJumpItem> _linmasScenarios = <_QuickJumpItem>[
  _QuickJumpItem(slug: 'presensi', label: 'Presensi'),
  _QuickJumpItem(slug: 'ronda', label: 'Ronda Malam'),
  _QuickJumpItem(slug: 'panic', label: 'Tombol Darurat'),
  _QuickJumpItem(slug: 'jaga-tanah', label: 'Jaga Tanah'),
  _QuickJumpItem(slug: 'bank-sampah', label: 'Bank Sampah'),
  _QuickJumpItem(slug: 'mijel', label: 'Minyak Jelantah'),
  _QuickJumpItem(slug: 'bansos', label: 'Lapor Bansos'),
  _QuickJumpItem(slug: 'jaga-incinerator', label: 'Jaga Incinerator'),
  _QuickJumpItem(slug: 'jaga-budidaya-ikan', label: 'Budidaya Ikan'),
  _QuickJumpItem(slug: 'pip', label: 'Jaga Indonesia Pintar'),
  _QuickJumpItem(slug: 'demografi', label: 'Demografi'),
  _QuickJumpItem(slug: 'aktivasi', label: 'Aktivasi'),
  _QuickJumpItem(slug: 'analisis', label: 'Analisis'),
  _QuickJumpItem(slug: 'member-chat', label: 'Chat Anggota'),
  _QuickJumpItem(slug: 'voucher', label: 'Voucher'),
  _QuickJumpItem(slug: 'survey', label: 'Survei'),
  _QuickJumpItem(slug: 'notifikasi', label: 'Notifikasi'),
  _QuickJumpItem(slug: 'profil', label: 'Edit Profil'),
];

/// Dual-mode shell for the Web Demo runtime:
/// - `embed == true`: full-bleed iframe viewport (with optional subtle pill if `controls == true`).
/// - `embed == false && width >= 840`: Light-First Calm Editorial canvas with 390x844 phone bezel + side control panel.
/// - `embed == false && width < 840`: full-screen mobile viewport with collapsible compact top demo bar.
class WebDemoShell extends StatefulWidget {
  const WebDemoShell({
    super.key,
    required this.controller,
    required this.options,
    required this.child,
  });

  final WebDemoSessionController controller;
  final WebDemoLaunchOptions options;
  final Widget child;

  @override
  State<WebDemoShell> createState() => _WebDemoShellState();
}

class _WebDemoShellState extends State<WebDemoShell>
    with SingleTickerProviderStateMixin {
  late final WebDemoPostMessageBridge _bridge;
  late final AnimationController _panelAnimController;
  late final Animation<double> _panelCurve;
  bool _mobileBarExpanded = false;
  bool _desktopPanelVisible = false;

  @override
  void initState() {
    super.initState();
    _panelAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
      reverseDuration: const Duration(milliseconds: 220),
      value: 0.0,
    );
    _panelCurve = CurvedAnimation(
      parent: _panelAnimController,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );

    _bridge = WebDemoPostMessageBridge(controller: widget.controller);
    _bridge.attach(emitReadyEvent: widget.options.embed);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.controller.consumePendingRoute();
    });
  }

  void _toggleDesktopPanel() {
    final nextVisible = !_desktopPanelVisible;
    setState(() => _desktopPanelVisible = nextVisible);
    final disableAnimations =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (disableAnimations) {
      _panelAnimController.value = nextVisible ? 1.0 : 0.0;
    } else if (nextVisible) {
      _panelAnimController.forward();
    } else {
      _panelAnimController.reverse();
    }
  }

  @override
  void dispose() {
    _panelAnimController.dispose();
    _bridge.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScrollConfiguration(
      behavior: const WebDemoScrollBehavior(),
      child: ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) {
          final keyedChild = KeyedSubtree(
            key: ValueKey<int>(widget.controller.sessionGeneration),
            child: widget.child,
          );

          if (widget.options.embed) {
            return _EmbedViewport(
              controls: widget.options.controls,
              controller: widget.controller,
              keyedChild: keyedChild,
            );
          }

          const colors = AppColorScheme.light;
          return Directionality(
            textDirection: TextDirection.ltr,
            child: Theme(
              data: AppTheme.lightTheme,
              child: Material(
                color: WebDemoPortalColors.canvas,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth >= 840) {
                      return _DesktopStage(
                        controls: widget.options.controls,
                        controller: widget.controller,
                        colors: colors,
                        keyedChild: keyedChild,
                        maxWidth: constraints.maxWidth,
                        panelVisible: _desktopPanelVisible,
                        panelAnimation: _panelCurve,
                        onTogglePanelVisible: _toggleDesktopPanel,
                      );
                    }
                    return _CompactStage(
                      controls: widget.options.controls,
                      controller: widget.controller,
                      keyedChild: keyedChild,
                      mobileBarExpanded: _mobileBarExpanded,
                      onToggleExpanded: () => setState(
                        () => _mobileBarExpanded = !_mobileBarExpanded,
                      ),
                    );
                  },
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _EmbedViewport extends StatelessWidget {
  const _EmbedViewport({
    required this.controls,
    required this.controller,
    required this.keyedChild,
  });

  final bool controls;
  final WebDemoSessionController controller;
  final Widget keyedChild;

  @override
  Widget build(BuildContext context) {
    final isDark = controller.themeMode == ThemeMode.dark;
    final screenWithStatusBar = WebDemoViewportMetrics(
      safeAreaPadding: WebDemoViewportMetrics.defaultPhonePadding,
      child: Stack(
        children: [
          Positioned.fill(child: keyedChild),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: IgnorePointer(
              child: _PhoneStatusBar(
                isDark: isDark,
                showDynamicIsland: true,
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 8,
            child: IgnorePointer(
              child: _PhoneHomeIndicator(isDark: isDark),
            ),
          ),
        ],
      ),
    );

    if (!controls) {
      return Directionality(
        textDirection: TextDirection.ltr,
        child: screenWithStatusBar,
      );
    }

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Stack(
        children: [
          Positioned.fill(child: screenWithStatusBar),
          Positioned(
            top: _PhoneStatusBar.height + 6,
            right: 12,
            child: SafeArea(
              child: Theme(
                data: AppTheme.lightTheme,
                child: Material(
                  color: WebDemoPortalColors.cardSurface.withValues(alpha: 0.96),
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                    side: const BorderSide(color: WebDemoPortalColors.cardBorder),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _MiniRolePill(
                          label: 'Masyarakat',
                          selected: controller.role == WebDemoRole.masyarakat,
                          onTap: () =>
                              controller.switchRole(WebDemoRole.masyarakat),
                        ),
                        const SizedBox(width: 4),
                        _MiniRolePill(
                          label: 'Linmas',
                          selected: controller.role == WebDemoRole.linmas,
                          onTap: () => controller.switchRole(WebDemoRole.linmas),
                        ),
                        const SizedBox(width: 4),
                        InkWell(
                          onTap: controller.resetDemo,
                          borderRadius: BorderRadius.circular(999),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              minWidth: 48,
                              minHeight: 48,
                            ),
                            child: const Center(
                              widthFactor: 1,
                              heightFactor: 1,
                              child: Icon(
                                Icons.refresh_rounded,
                                size: 18,
                                color: WebDemoPortalColors.forestInk,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DesktopStage extends StatelessWidget {
  const _DesktopStage({
    required this.controls,
    required this.controller,
    required this.colors,
    required this.keyedChild,
    required this.maxWidth,
    required this.panelVisible,
    required this.panelAnimation,
    required this.onTogglePanelVisible,
  });

  final bool controls;
  final WebDemoSessionController controller;
  final AppColorScheme colors;
  final Widget keyedChild;
  final double maxWidth;
  final bool panelVisible;
  final Animation<double> panelAnimation;
  final VoidCallback onTogglePanelVisible;

  @override
  Widget build(BuildContext context) {
    final baseMediaQuery = MediaQueryData.fromView(View.of(context));
    final panelWidth = (maxWidth - 485).clamp(340.0, 480.0);

    return Stack(
      children: [
        Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(2.5),
                  decoration: BoxDecoration(
                    color: colors.textSecondary.withValues(alpha: 0.72),
                    borderRadius: BorderRadius.circular(54),
                    boxShadow: [
                      BoxShadow(
                        color: colors.shadow,
                        blurRadius: 32,
                        offset: const Offset(0, 14),
                      ),
                    ],
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(51.5),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(42),
                      child: SizedBox(
                        key: const ValueKey<String>('web_demo_bezel'),
                        width: 390,
                        height: 844,
                        child: WebDemoViewportMetrics(
                          safeAreaPadding:
                              WebDemoViewportMetrics.defaultPhonePadding,
                          child: Stack(
                            children: [
                              Positioned.fill(
                                child: MediaQuery(
                                  data: baseMediaQuery.copyWith(
                                    size: const Size(390, 844),
                                    padding: WebDemoViewportMetrics
                                        .defaultPhonePadding,
                                    viewPadding: WebDemoViewportMetrics
                                        .defaultPhonePadding,
                                  ),
                                  child: keyedChild,
                                ),
                              ),
                              Positioned(
                                top: 0,
                                left: 0,
                                right: 0,
                                child: IgnorePointer(
                                  child: _PhoneStatusBar(
                                    isDark:
                                        controller.themeMode == ThemeMode.dark,
                                    showDynamicIsland: true,
                                  ),
                                ),
                              ),
                              Positioned(
                                left: 0,
                                right: 0,
                                bottom: 8,
                                child: IgnorePointer(
                                  child: _PhoneHomeIndicator(
                                    isDark:
                                        controller.themeMode == ThemeMode.dark,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (controls)
                  AnimatedBuilder(
                    animation: panelAnimation,
                    builder: (context, child) {
                      final t = panelAnimation.value;
                      if (t <= 0.0) {
                        return const SizedBox.shrink();
                      }
                      final content = IgnorePointer(
                        ignoring: !panelVisible,
                        child: Opacity(
                          opacity: t.clamp(0.0, 1.0),
                          child: Transform.translate(
                            offset: Offset(20 * (1 - t), 0),
                            child: child,
                          ),
                        ),
                      );
                      if (t >= 1.0) {
                        return content;
                      }
                      return ClipRect(
                        child: Align(
                          alignment: Alignment.topLeft,
                          widthFactor: t.clamp(0.0, 1.0),
                          child: content,
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.only(left: 24),
                      child: SizedBox(
                        width: panelWidth,
                        child: _SideControlPanel(
                          controller: controller,
                          panelWidth: panelWidth,
                          onHide: onTogglePanelVisible,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (controls)
          Positioned(
            top: 20,
            right: 24,
            child: AnimatedBuilder(
              animation: panelAnimation,
              builder: (context, child) {
                final showT = (1.0 - panelAnimation.value).clamp(0.0, 1.0);
                if (showT <= 0.0) {
                  return const SizedBox.shrink();
                }
                return IgnorePointer(
                  ignoring: panelVisible,
                  child: Opacity(
                    opacity: showT,
                    child: Transform.translate(
                      offset: Offset(0, -8 * (1 - showT)),
                      child: Transform.scale(
                        scale: 0.94 + 0.06 * showT,
                        alignment: Alignment.topRight,
                        child: child,
                      ),
                    ),
                  ),
                );
              },
              child: _ShowPortalButton(onTap: onTogglePanelVisible),
            ),
          ),
      ],
    );
  }
}

class _CompactStage extends StatelessWidget {
  const _CompactStage({
    required this.controls,
    required this.controller,
    required this.keyedChild,
    required this.mobileBarExpanded,
    required this.onToggleExpanded,
  });

  final bool controls;
  final WebDemoSessionController controller;
  final Widget keyedChild;
  final bool mobileBarExpanded;
  final VoidCallback onToggleExpanded;

  @override
  Widget build(BuildContext context) {
    if (!controls) {
      return keyedChild;
    }

    return Column(
      children: [
        SafeArea(
          bottom: false,
          child: Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: WebDemoPortalColors.cardSurface,
              border: Border(
                bottom: BorderSide(color: WebDemoPortalColors.cardBorder),
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.tune_rounded,
                      size: 18,
                      color: WebDemoPortalColors.goldAccent,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Mode Simulasi (${controller.role == WebDemoRole.linmas ? 'Linmas' : 'Masyarakat'})',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.labelLarge.copyWith(
                          color: WebDemoPortalColors.forestInk,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 48,
                      height: 48,
                      child: IconButton(
                        onPressed: onToggleExpanded,
                        icon: Icon(
                          mobileBarExpanded
                              ? Icons.expand_less_rounded
                              : Icons.expand_more_rounded,
                          color: WebDemoPortalColors.forestInk,
                        ),
                      ),
                    ),
                  ],
                ),
                if (mobileBarExpanded) ...[
                  const SizedBox(height: 8),
                  _RoleToggleRow(controller: controller),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _ThemeToggleRow(
                          controller: controller,
                        ),
                      ),
                      const SizedBox(width: 8),
                      _ResetDemoButton(
                        onTap: controller.resetDemo,
                        compact: true,
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
        Expanded(child: keyedChild),
      ],
    );
  }
}

class _SideControlPanel extends StatelessWidget {
  const _SideControlPanel({
    required this.controller,
    required this.panelWidth,
    required this.onHide,
  });

  final WebDemoSessionController controller;
  final double panelWidth;
  final VoidCallback onHide;

  @override
  Widget build(BuildContext context) {
    final scenarios = controller.role == WebDemoRole.linmas
        ? _linmasScenarios
        : _masyarakatScenarios;
    final useTwoColumnToggles = panelWidth >= 440;

    return Container(
      key: const ValueKey<String>('web_demo_portal_card'),
      decoration: BoxDecoration(
        color: WebDemoPortalColors.cardSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: WebDemoPortalColors.cardBorder,
          width: 1.2,
        ),
        boxShadow: const [
          BoxShadow(
            color: WebDemoPortalColors.cardShadow,
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: CustomPaint(
        foregroundPainter: const _EditorialCornerBracketsPainter(),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 16, 22, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      'Portal Simulasi',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.headlineSmall.copyWith(
                        color: WebDemoPortalColors.forestInk,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _HidePortalButton(onTap: onHide),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Ganti peran pengguna, tema tampilan, atau lompat langsung ke fitur aktif.',
                style: AppTextStyles.bodySmall.copyWith(
                  color: WebDemoPortalColors.oliveMuted,
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 8),
              const Divider(
                color: WebDemoPortalColors.divider,
                height: 1,
                thickness: 1,
              ),
              const SizedBox(height: 8),
              if (useTwoColumnToggles)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 11,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Peran Aktif',
                            style: AppTextStyles.labelLarge.copyWith(
                              color: WebDemoPortalColors.forestInk,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          _RoleToggleRow(controller: controller),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 9,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Tema Tampilan',
                            style: AppTextStyles.labelLarge.copyWith(
                              color: WebDemoPortalColors.forestInk,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          _ThemeToggleRow(controller: controller),
                        ],
                      ),
                    ),
                  ],
                )
              else ...[
                Text(
                  'Peran Aktif',
                  style: AppTextStyles.labelLarge.copyWith(
                    color: WebDemoPortalColors.forestInk,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                _RoleToggleRow(controller: controller),
                const SizedBox(height: 12),
                Text(
                  'Tema Tampilan',
                  style: AppTextStyles.labelLarge.copyWith(
                    color: WebDemoPortalColors.forestInk,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                _ThemeToggleRow(controller: controller),
              ],
              const SizedBox(height: 10),
              Text(
                'Quick Jump',
                style: AppTextStyles.labelLarge.copyWith(
                  color: WebDemoPortalColors.forestInk,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: scenarios
                    .map(
                      (item) => _ScenarioChip(
                        label: item.label,
                        onTap: () => controller.navigateToSlug(item.slug),
                      ),
                    )
                    .toList(growable: false),
              ),
              const SizedBox(height: 10),
              const Divider(
                color: WebDemoPortalColors.divider,
                height: 1,
                thickness: 1,
              ),
              const SizedBox(height: 10),
              _ResetDemoButton(
                onTap: controller.resetDemo,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HidePortalButton extends StatelessWidget {
  const _HidePortalButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Sembunyikan Portal Simulasi',
      child: Material(
        key: const ValueKey<String>('web_demo_hide_portal_button'),
        color: WebDemoPortalColors.traySurface,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          hoverColor: WebDemoPortalColors.traySurfacePressed,
          child: Container(
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: WebDemoPortalColors.cardBorder),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.visibility_off_outlined,
                  size: 16,
                  color: WebDemoPortalColors.oliveMuted,
                ),
                const SizedBox(width: 5),
                Text(
                  'Sembunyikan',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.labelSmall.copyWith(
                    color: WebDemoPortalColors.oliveText,
                    fontWeight: FontWeight.w600,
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

class _ShowPortalButton extends StatelessWidget {
  const _ShowPortalButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Tampilkan Portal Simulasi',
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [
            BoxShadow(
              color: WebDemoPortalColors.cardShadow,
              blurRadius: 16,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          key: const ValueKey<String>('web_demo_show_portal_button'),
          color: WebDemoPortalColors.cardSurface,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(14),
            hoverColor: WebDemoPortalColors.traySurface,
            child: Container(
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: WebDemoPortalColors.cardBorder,
                  width: 1.2,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.tune_rounded,
                    size: 18,
                    color: WebDemoPortalColors.goldAccent,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Portal Simulasi',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.labelLarge.copyWith(
                      color: WebDemoPortalColors.forestInk,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EditorialCornerBracketsPainter extends CustomPainter {
  const _EditorialCornerBracketsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const inset = 12.0;
    const arm = 14.0;
    const cornerRadius = 6.0;

    final paint = Paint()
      ..color = WebDemoPortalColors.goldAccent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final topLeft = Path()
      ..moveTo(inset, inset + arm)
      ..lineTo(inset, inset + cornerRadius)
      ..quadraticBezierTo(inset, inset, inset + cornerRadius, inset)
      ..lineTo(inset + arm, inset);

    final bottomRight = Path()
      ..moveTo(size.width - inset - arm, size.height - inset)
      ..lineTo(size.width - inset - cornerRadius, size.height - inset)
      ..quadraticBezierTo(
        size.width - inset,
        size.height - inset,
        size.width - inset,
        size.height - inset - cornerRadius,
      )
      ..lineTo(size.width - inset, size.height - inset - arm);

    canvas.drawPath(topLeft, paint);
    canvas.drawPath(bottomRight, paint);
  }

  @override
  bool shouldRepaint(covariant _EditorialCornerBracketsPainter oldDelegate) =>
      false;
}

class _RoleToggleRow extends StatelessWidget {
  const _RoleToggleRow({
    required this.controller,
  });

  final WebDemoSessionController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: WebDemoPortalColors.traySurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: WebDemoPortalColors.cardBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SegmentedOptionButton(
              label: 'Masyarakat',
              icon: Icons.person_outline_rounded,
              selected: controller.role == WebDemoRole.masyarakat,
              onTap: () => controller.switchRole(WebDemoRole.masyarakat),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _SegmentedOptionButton(
              label: 'Linmas',
              icon: Icons.shield_outlined,
              selected: controller.role == WebDemoRole.linmas,
              onTap: () => controller.switchRole(WebDemoRole.linmas),
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemeToggleRow extends StatelessWidget {
  const _ThemeToggleRow({
    required this.controller,
  });

  final WebDemoSessionController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: WebDemoPortalColors.traySurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: WebDemoPortalColors.cardBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SegmentedOptionButton(
              label: 'Terang',
              icon: Icons.light_mode_outlined,
              selected: controller.themeMode != ThemeMode.dark,
              onTap: () => controller.setThemeMode(ThemeMode.light),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _SegmentedOptionButton(
              label: 'Gelap',
              icon: Icons.dark_mode_outlined,
              selected: controller.themeMode == ThemeMode.dark,
              onTap: () => controller.setThemeMode(ThemeMode.dark),
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentedOptionButton extends StatelessWidget {
  const _SegmentedOptionButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? WebDemoPortalColors.forestInk : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        hoverColor: selected
            ? WebDemoPortalColors.forestInk
            : WebDemoPortalColors.traySurfacePressed,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
          alignment: Alignment.center,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 15,
                color: selected
                    ? WebDemoPortalColors.goldOnDark
                    : WebDemoPortalColors.oliveMuted,
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.labelLarge.copyWith(
                    fontSize: 13,
                    color: selected
                        ? WebDemoPortalColors.onForest
                        : WebDemoPortalColors.oliveText,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScenarioChip extends StatelessWidget {
  const _ScenarioChip({
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: WebDemoPortalColors.traySurface,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        hoverColor: WebDemoPortalColors.traySurfacePressed,
        splashColor: WebDemoPortalColors.cardBorder,
        child: Container(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: WebDemoPortalColors.cardBorder),
          ),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.labelMedium.copyWith(
                color: WebDemoPortalColors.oliveText,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ResetDemoButton extends StatelessWidget {
  const _ResetDemoButton({
    required this.onTap,
    this.compact = false,
  });

  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: WebDemoPortalColors.ctaShadow,
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: WebDemoPortalColors.forestInk,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            constraints: const BoxConstraints(minHeight: 50),
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 14 : 18,
              vertical: 12,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
              children: [
                const Icon(
                  Icons.restart_alt_rounded,
                  size: 19,
                  color: WebDemoPortalColors.goldOnDark,
                ),
                const SizedBox(width: 8),
                Text(
                  'Reset Demo',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.labelLarge.copyWith(
                    color: WebDemoPortalColors.onForest,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.1,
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

class _MiniRolePill extends StatelessWidget {
  const _MiniRolePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? WebDemoPortalColors.forestInk : Colors.transparent,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.labelMedium.copyWith(
                  color: selected
                      ? WebDemoPortalColors.onForest
                      : WebDemoPortalColors.oliveText,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}


class _PhoneStatusBar extends StatefulWidget {
  const _PhoneStatusBar({
    required this.isDark,
    required this.showDynamicIsland,
  });

  static const double height = 54;

  final bool isDark;
  final bool showDynamicIsland;

  @override
  State<_PhoneStatusBar> createState() => _PhoneStatusBarState();
}

class _PhoneStatusBarState extends State<_PhoneStatusBar> {
  late DateTime _now;
  Timer? _clockTimer;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _clockTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (!mounted) return;
      final current = DateTime.now();
      if (current.minute != _now.minute || current.hour != _now.hour) {
        setState(() => _now = current);
      }
    });
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    super.dispose();
  }

  String _formattedTime() {
    final hh = _now.hour.toString().padLeft(2, '0');
    final mm = _now.minute.toString().padLeft(2, '0');
    return '$hh.$mm';
  }

  @override
  Widget build(BuildContext context) {
    final foreground = widget.isDark ? Colors.white : Colors.black;

    return SizedBox(
      key: const ValueKey<String>('web_demo_phone_status_bar'),
      height: _PhoneStatusBar.height,
      width: double.infinity,
      child: Padding(
        padding: const EdgeInsets.only(left: 26, right: 24, top: 10),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Row(
              children: [
                SizedBox(
                  width: 82,
                  child: Center(
                    child: Text(
                      _formattedTime(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.labelLarge.copyWith(
                        color: foreground,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _SignalDots(color: foreground),
                    const SizedBox(width: 6),
                    Icon(
                      Icons.wifi_rounded,
                      size: 16,
                      color: foreground,
                    ),
                    const SizedBox(width: 6),
                    _IosBatteryIcon(color: foreground),
                  ],
                ),
              ],
            ),
            if (widget.showDynamicIsland)
              Container(
                key: const ValueKey<String>('web_demo_dynamic_island'),
                width: 110,
                height: 32,
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SignalDots extends StatelessWidget {
  const _SignalDots({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    final muted = color.withValues(alpha: 0.35);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 4; i++) ...[
          if (i > 0) const SizedBox(width: 2.5),
          Container(
            width: 3.5,
            height: 3.5,
            decoration: BoxDecoration(
              color: muted,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ],
    );
  }
}

class _IosBatteryIcon extends StatelessWidget {
  const _IosBatteryIcon({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 24,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3.5),
          ),
        ),
        const SizedBox(width: 1.5),
        Container(
          width: 2,
          height: 4.5,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.8),
            borderRadius: const BorderRadius.only(
              topRight: Radius.circular(1.5),
              bottomRight: Radius.circular(1.5),
            ),
          ),
        ),
      ],
    );
  }
}

class _PhoneHomeIndicator extends StatelessWidget {
  const _PhoneHomeIndicator({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        key: const ValueKey<String>('web_demo_home_indicator'),
        width: 134,
        height: 5,
        decoration: BoxDecoration(
          color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.25),
          borderRadius: BorderRadius.circular(999),
        ),
      ),
    );
  }
}
