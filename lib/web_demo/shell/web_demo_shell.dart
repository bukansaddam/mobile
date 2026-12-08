import 'dart:async';

import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/theme/app_theme.dart';
import 'package:akar/web_demo/bridge/web_demo_post_message_bridge.dart';
import 'package:akar/web_demo/session/web_demo_launch_options.dart';
import 'package:akar/web_demo/session/web_demo_session_controller.dart';
import 'package:akar/web_demo/shell/web_demo_scroll_behavior.dart';
import 'package:akar/web_demo/store/web_demo_session_store.dart';
import 'package:material_ui/material_ui.dart';

class _QuickJumpItem {
  const _QuickJumpItem({required this.slug, required this.label});

  final String slug;
  final String label;
}

const List<_QuickJumpItem> _masyarakatScenarios = <_QuickJumpItem>[
  _QuickJumpItem(slug: 'aduan', label: 'Aduan Saya'),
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

class _WebDemoShellState extends State<WebDemoShell> {
  late final WebDemoPostMessageBridge _bridge;
  bool _mobileBarExpanded = false;

  @override
  void initState() {
    super.initState();
    _bridge = WebDemoPostMessageBridge(controller: widget.controller);
    _bridge.attach(emitReadyEvent: widget.options.embed);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.controller.consumePendingRoute();
    });
  }

  @override
  void dispose() {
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
                color: colors.background,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth >= 840) {
                      return _DesktopStage(
                        controls: widget.options.controls,
                        controller: widget.controller,
                        colors: colors,
                        keyedChild: keyedChild,
                      );
                    }
                    return _CompactStage(
                      controls: widget.options.controls,
                      controller: widget.controller,
                      colors: colors,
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
    final screenWithStatusBar = Column(
      children: [
        _PhoneStatusBar(
          isDark: isDark,
          showCameraCutout: false,
          onNotificationTap: () => controller.navigateToSlug('notifikasi'),
        ),
        Expanded(child: keyedChild),
      ],
    );

    if (!controls) {
      return Directionality(
        textDirection: TextDirection.ltr,
        child: screenWithStatusBar,
      );
    }

    const colors = AppColorScheme.light;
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
                  color: colors.surface.withValues(alpha: 0.94),
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                    side: BorderSide(color: colors.border),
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
                            child: Center(
                              widthFactor: 1,
                              heightFactor: 1,
                              child: Icon(
                                Icons.refresh_rounded,
                                size: 18,
                                color: colors.primaryDark,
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
  });

  final bool controls;
  final WebDemoSessionController controller;
  final AppColorScheme colors;
  final Widget keyedChild;

  @override
  Widget build(BuildContext context) {
    final baseMediaQuery = MediaQueryData.fromView(View.of(context));

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(34),
                border: Border.all(color: colors.borderStrong, width: 6),
                boxShadow: [
                  BoxShadow(
                    color: colors.shadow,
                    blurRadius: 28,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: SizedBox(
                  key: const ValueKey<String>('web_demo_bezel'),
                  width: 390,
                  height: 844,
                  child: Column(
                    children: [
                      _PhoneStatusBar(
                        isDark: controller.themeMode == ThemeMode.dark,
                        showCameraCutout: true,
                        onNotificationTap: () =>
                            controller.navigateToSlug('notifikasi'),
                      ),
                      Expanded(
                        child: MediaQuery(
                          data: baseMediaQuery.copyWith(
                            size: const Size(
                              390,
                              844 - _PhoneStatusBar.height,
                            ),
                            padding: EdgeInsets.zero,
                            viewPadding: EdgeInsets.zero,
                          ),
                          child: keyedChild,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (controls) ...[
              const SizedBox(width: 24),
              ConstrainedBox(
                constraints: const BoxConstraints(
                  minWidth: 320,
                  maxWidth: 360,
                  maxHeight: 844,
                ),
                child: _SideControlPanel(
                  controller: controller,
                  colors: colors,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CompactStage extends StatelessWidget {
  const _CompactStage({
    required this.controls,
    required this.controller,
    required this.colors,
    required this.keyedChild,
    required this.mobileBarExpanded,
    required this.onToggleExpanded,
  });

  final bool controls;
  final WebDemoSessionController controller;
  final AppColorScheme colors;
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
            decoration: BoxDecoration(
              color: colors.surface,
              border: Border(bottom: BorderSide(color: colors.border)),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: colors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Mode Simulasi (${controller.role == WebDemoRole.linmas ? 'Linmas' : 'Masyarakat'})',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.labelLarge.copyWith(
                          color: colors.textPrimary,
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
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                if (mobileBarExpanded) ...[
                  const SizedBox(height: 8),
                  _RoleToggleRow(controller: controller, colors: colors),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _ThemeToggleRow(
                          controller: controller,
                          colors: colors,
                        ),
                      ),
                      const SizedBox(width: 8),
                      _ResetDemoButton(
                        onTap: controller.resetDemo,
                        colors: colors,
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
    required this.colors,
  });

  final WebDemoSessionController controller;
  final AppColorScheme colors;

  @override
  Widget build(BuildContext context) {
    final scenarios = controller.role == WebDemoRole.linmas
        ? _linmasScenarios
        : _masyarakatScenarios;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.border),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: colors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Portal Simulasi',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.headlineSmall.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Ganti peran pengguna, tema tampilan, atau lompat langsung ke fitur aktif.',
              style: AppTextStyles.bodySmall.copyWith(
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Peran Aktif',
              style: AppTextStyles.labelLarge.copyWith(
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            _RoleToggleRow(controller: controller, colors: colors),
            const SizedBox(height: 16),
            Text(
              'Tema Tampilan',
              style: AppTextStyles.labelLarge.copyWith(
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            _ThemeToggleRow(controller: controller, colors: colors),
            const SizedBox(height: 20),
            Text(
              'Quick Jump',
              style: AppTextStyles.labelLarge.copyWith(
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: scenarios
                  .map(
                    (item) => _ScenarioChip(
                      label: item.label,
                      colors: colors,
                      onTap: () => controller.navigateToSlug(item.slug),
                    ),
                  )
                  .toList(growable: false),
            ),
            const SizedBox(height: 24),
            Divider(color: colors.divider, height: 1),
            const SizedBox(height: 16),
            _ResetDemoButton(
              onTap: controller.resetDemo,
              colors: colors,
            ),
          ],
        ),
      ),
    );
  }
}

class _RoleToggleRow extends StatelessWidget {
  const _RoleToggleRow({
    required this.controller,
    required this.colors,
  });

  final WebDemoSessionController controller;
  final AppColorScheme colors;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _SegmentedOptionButton(
            label: 'Masyarakat',
            selected: controller.role == WebDemoRole.masyarakat,
            colors: colors,
            onTap: () => controller.switchRole(WebDemoRole.masyarakat),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _SegmentedOptionButton(
            label: 'Linmas',
            selected: controller.role == WebDemoRole.linmas,
            colors: colors,
            onTap: () => controller.switchRole(WebDemoRole.linmas),
          ),
        ),
      ],
    );
  }
}

class _ThemeToggleRow extends StatelessWidget {
  const _ThemeToggleRow({
    required this.controller,
    required this.colors,
  });

  final WebDemoSessionController controller;
  final AppColorScheme colors;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _SegmentedOptionButton(
            label: 'Terang',
            selected: controller.themeMode != ThemeMode.dark,
            colors: colors,
            onTap: () => controller.setThemeMode(ThemeMode.light),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _SegmentedOptionButton(
            label: 'Gelap',
            selected: controller.themeMode == ThemeMode.dark,
            colors: colors,
            onTap: () => controller.setThemeMode(ThemeMode.dark),
          ),
        ),
      ],
    );
  }
}

class _SegmentedOptionButton extends StatelessWidget {
  const _SegmentedOptionButton({
    required this.label,
    required this.selected,
    required this.colors,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final AppColorScheme colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? colors.primary : colors.surfaceVariant,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? colors.primaryDark : colors.border,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.labelLarge.copyWith(
              color: selected ? colors.onPrimary : colors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

class _ScenarioChip extends StatelessWidget {
  const _ScenarioChip({
    required this.label,
    required this.colors,
    required this.onTap,
  });

  final String label;
  final AppColorScheme colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: colors.primaryLight,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: colors.primaryBorder),
          ),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.labelMedium.copyWith(
                color: colors.primaryDark,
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
    required this.colors,
    this.compact = false,
  });

  final VoidCallback onTap;
  final AppColorScheme colors;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: colors.surfaceVariant,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 12 : 16,
            vertical: 10,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: colors.borderStrong),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
            children: [
              Icon(
                Icons.restart_alt_rounded,
                size: 18,
                color: colors.primaryDark,
              ),
              const SizedBox(width: 8),
              Text(
                'Reset Demo',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.labelLarge.copyWith(
                  color: colors.primaryDark,
                ),
              ),
            ],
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
    const colors = AppColorScheme.light;
    return Material(
      color: selected ? colors.primary : Colors.transparent,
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
                  color: selected ? colors.onPrimary : colors.textPrimary,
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
    required this.showCameraCutout,
    required this.onNotificationTap,
  });

  static const double height = 36;

  final bool isDark;
  final bool showCameraCutout;
  final VoidCallback onNotificationTap;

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
    return '$hh:$mm';
  }

  @override
  Widget build(BuildContext context) {
    final colors = widget.isDark ? AppColorScheme.dark : AppColorScheme.light;
    final foreground = colors.textPrimary;

    return Material(
      key: const ValueKey<String>('web_demo_phone_status_bar'),
      color: colors.surface,
      child: Container(
        height: _PhoneStatusBar.height,
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: colors.divider.withValues(alpha: 0.6),
              width: 0.5,
            ),
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Row(
              children: [
                Text(
                  _formattedTime(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.labelMedium.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(width: 6),
                Semantics(
                  label: 'Notifikasi',
                  button: true,
                  child: InkWell(
                    key: const ValueKey<String>('web_demo_status_bar_notif'),
                    onTap: widget.onNotificationTap,
                    borderRadius: BorderRadius.circular(999),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Icon(
                            Icons.notifications_none_rounded,
                            size: 15,
                            color: foreground,
                          ),
                          Positioned(
                            right: -1,
                            top: -1,
                            child: Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: colors.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                Icon(
                  Icons.signal_cellular_alt_rounded,
                  size: 15,
                  color: foreground,
                ),
                const SizedBox(width: 5),
                Icon(
                  Icons.wifi_rounded,
                  size: 15,
                  color: foreground,
                ),
                const SizedBox(width: 5),
                Text(
                  '98%',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.labelSmall.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 2),
                Icon(
                  Icons.battery_full_rounded,
                  size: 16,
                  color: foreground,
                ),
              ],
            ),
            if (widget.showCameraCutout)
              IgnorePointer(
                child: Container(
                  width: 72,
                  height: 18,
                  decoration: BoxDecoration(
                    color: widget.isDark
                        ? colors.background
                        : colors.textPrimary,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
