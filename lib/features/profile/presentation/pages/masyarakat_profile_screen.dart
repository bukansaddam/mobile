import 'package:akar/core/di/injection_container.dart';
import 'package:akar/core/offline/offline_queue_local_datasource.dart';
import 'package:akar/core/routes/app_router.dart';
import 'package:akar/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:akar/core/services/audio_alarm_service.dart';
import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/core/widgets/app_dialogs.dart';
import 'package:akar/core/widgets/app_network_image.dart';
import 'package:akar/core/widgets/app_toast.dart';
import 'package:akar/core/widgets/theme_mode_selector_tile.dart';
import 'package:akar/features/auth/domain/entities/auth_entity.dart';
import 'package:akar/features/auth/presentation/bloc/auth_bloc/auth_bloc.dart';
import 'package:akar/features/profile/presentation/bloc/profile_bloc/profile_bloc.dart';
import 'package:akar/features/masyarakat/complaint/presentation/models/complaint_item.dart';
import 'package:akar/features/masyarakat/complaint/presentation/bloc/my_complaint_list_bloc/my_complaint_list_bloc.dart';
import 'package:akar/features/masyarakat/linmas_application/domain/entities/linmas_application_entity.dart';
import 'package:akar/features/masyarakat/linmas_application/presentation/bloc/linmas_application_bloc/linmas_application_bloc.dart';
import 'package:akar/features/permissions/presentation/widgets/profile_permissions_sheet.dart';
import 'package:akar/features/profile/presentation/widgets/profile_settings_group.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MasyarakatProfileScreen extends StatefulWidget {
  final bool showNotificationSettings;
  final bool showChangePasswordMenu;

  const MasyarakatProfileScreen({
    super.key,
    this.showNotificationSettings = false,
    this.showChangePasswordMenu = false,
  });

  @override
  State<MasyarakatProfileScreen> createState() =>
      _MasyarakatProfileScreenState();
}

class _MasyarakatProfileScreenState extends State<MasyarakatProfileScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<ProfileBloc>().add(GetProfileEvent());
      }
    });
  }

  void _showNotificationSettingsSheet(BuildContext context) {
    final audioService = sl<AudioAlarmService>();
    bool soundEnabled = audioService.soundEnabled;
    double volume = audioService.volume;
    final colors = context.appColors;

    showModalBottomSheet(
      context: context,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        final sheetColors = sheetContext.appColors;
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Material(
              color: sheetColors.surface,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
              child: Container(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        AkarSvgIcon(
                          AkarIconName.notification,
                          style: AkarIconStyle.bold,
                          color: sheetColors.error,
                          cutoutColor: sheetColors.surface,
                          size: 24,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Notifikasi & Alarm Dering Bencana',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: sheetColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Atur peringatan darurat berdering ketika ada potensi bencana alam di sekitar Anda.',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: sheetColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 20),

                    SwitchListTile(
                      value: soundEnabled,
                      onChanged: (val) {
                        setModalState(() {
                          soundEnabled = val;
                        });
                        audioService.setSoundEnabled(val);
                      },
                      activeTrackColor: sheetColors.errorSolid,
                      title: Text(
                        'Dering Sirine Bencana Alam',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: sheetColors.textPrimary,
                        ),
                      ),
                      subtitle: Text(
                        'Memutar sirine berdurasi kontinu saat ada bahaya gempa/banjir.',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: sheetColors.textMuted,
                        ),
                      ),
                    ),

                    const Divider(height: 20),

                    Text(
                      'Volume Suara Sirine Alarm',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: sheetColors.textSecondary,
                      ),
                    ),
                    Row(
                      children: [
                        AkarSvgIcon(
                          AkarIconName.volume,
                          color: sheetColors.textMuted,
                          size: 22,
                        ),
                        Expanded(
                          child: Slider(
                            value: volume,
                            min: 0.1,
                            max: 1.0,
                            activeColor: sheetColors.errorSolid,
                            onChanged: soundEnabled
                                ? (val) {
                                    setModalState(() {
                                      volume = val;
                                    });
                                    audioService.setVolume(val);
                                  }
                                : null,
                          ),
                        ),
                        AkarSvgIcon(
                          AkarIconName.volume,
                          style: AkarIconStyle.bold,
                          color: sheetColors.error,
                          cutoutColor: sheetColors.surface,
                          size: 22,
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    SizedBox(
                      width: double.infinity,
                      height: 44,
                      child: OutlinedButton.icon(
                        onPressed: soundEnabled
                            ? () {
                                audioService.playTestAlarm();
                                AppToast.showInfo(
                                  context,
                                  message: '🔔 Memutar sampel suara alarm sirine darurat (4 detik)...',
                                );
                              }
                            : null,
                        icon: AkarSvgIcon(
                          AkarIconName.play,
                          style: AkarIconStyle.bold,
                          color: sheetColors.error,
                          cutoutColor: sheetColors.surface,
                          size: 20,
                        ),
                        label: Text(
                          'Uji Dering Sirine (Sound Test)',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: sheetColors.error,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: sheetColors.errorBorder),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  MyComplaintListState _watchMyComplaintState(BuildContext context) {
    try {
      return context.watch<MyComplaintListBloc>().state;
    } catch (_) {
      return const MyComplaintListState();
    }
  }

  LinmasApplicationState _watchLinmasApplicationState(BuildContext context) {
    try {
      return context.watch<LinmasApplicationBloc>().state;
    } catch (_) {
      return const LinmasApplicationState();
    }
  }

  Future<void> _openLinmasApplication(
    BuildContext context, {
    int? userId,
  }) async {
    await AppRouter.toLinmasApplication(context);
    if (!context.mounted) return;
    try {
      context.read<LinmasApplicationBloc>().add(
        FetchLinmasApplicationEvent(userId: userId),
      );
    } catch (_) {}
  }

  Future<void> _onRefresh(BuildContext context) async {
    context.read<ProfileBloc>().add(GetProfileEvent());
    try {
      context.read<MyComplaintListBloc>().add(
        const FetchMyComplaintsEvent(isRefresh: true),
      );
    } catch (_) {}
    try {
      final authState = context.read<AuthBloc>().state;
      final userId = authState is AuthAuthenticated ? authState.user.id : null;
      context.read<LinmasApplicationBloc>().add(
        FetchLinmasApplicationEvent(userId: userId),
      );
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final authState = context.watch<AuthBloc>().state;
    final activeThemeMode =
        ThemeModeSelectorTile.maybeWatchBloc(context)?.state.themeMode ??
        ThemeMode.light;
    final complaintState = _watchMyComplaintState(context);
    final currentUser = authState is AuthAuthenticated ? authState.user : null;
    final userName = currentUser?.name ?? 'Warga Masyarakat';
    final userContact =
        currentUser?.email ?? currentUser?.phoneNumber ?? 'Warga Terdaftar';

    final statuses = complaintState.items
        .map((report) => complaintStatusFromCode(report.status))
        .toList();
    final totalLaporanCount = complaintState.total > complaintState.items.length
        ? complaintState.total
        : complaintState.items.length;
    final inProgressCount = statuses
        .where(
          (status) =>
              status == ComplaintStatus.inProgress ||
              status == ComplaintStatus.verified ||
              status == ComplaintStatus.received ||
              status == ComplaintStatus.pending,
        )
        .length;
    final completedCount = statuses
        .where((status) => status == ComplaintStatus.completed)
        .length;

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () => _onRefresh(context),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          child: Column(
            children: [
              Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.topCenter,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 40, 20, 20),
                    child: Column(
                      children: [
                        _buildAvatar(
                          colors,
                          userName,
                          currentUser?.displayProfilePic,
                        ),

                        const SizedBox(height: 16),

                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: colors.surface,
                            borderRadius: BorderRadius.circular(24),
                            border: colors.isDark
                                ? Border.all(color: colors.border)
                                : null,
                            boxShadow: [
                              BoxShadow(
                                color: colors.shadow,
                                blurRadius: 20,
                                offset: const Offset(0, 8),
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          userName,
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w800,
                                            color: colors.textPrimary,
                                            letterSpacing: -0.2,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          userContact,
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w500,
                                            color: colors.textMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: colors.primaryLight,
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: colors.primary.withAlpha(40),
                                        width: 1,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        AkarSvgIcon(
                                          AkarIconName.shield,
                                          style: AkarIconStyle.bold,
                                          color: colors.primaryDark,
                                          cutoutColor: colors.primaryLight,
                                          size: 15,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          'Warga Terdaftar',
                                          style: TextStyle(
                                            color: colors.primaryDark,
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),

                              // shortcut: kartu poin disembunyikan untuk Masyarakat, saat ini poin khusus Linmas.
                              const SizedBox(height: 18),

                              Row(
                                children: [
                                  _buildStatCard(
                                    colors: colors,
                                    number: '$totalLaporanCount',
                                    label: 'Laporan',
                                  ),
                                  const SizedBox(width: 10),
                                  _buildStatCard(
                                    colors: colors,
                                    number: '$inProgressCount',
                                    label: 'Proses',
                                  ),
                                  const SizedBox(width: 10),
                                  _buildStatCard(
                                    colors: colors,
                                    number: '$completedCount',
                                    label: 'Selesai',
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 16),

                        _buildLinmasEntryCard(
                          context,
                          colors: colors,
                          appState: _watchLinmasApplicationState(context),
                          userId: currentUser?.id,
                        ),

                        const SizedBox(height: 20),

                        const ProfileSettingsSectionLabel(
                          title: 'Pengaturan Akun',
                        ),
                        ProfileMenuGroupCard(
                          children: [
                            ProfileMenuItem(
                              icon: AkarIconName.person,
                              title: 'Edit Profil Saya',
                              onTap: () => AppRouter.toEditProfile(context),
                            ),
                            if (widget.showNotificationSettings)
                              ProfileMenuItem(
                                icon: AkarIconName.notification,
                                title: 'Pengaturan Notifikasi & Alarm Bencana',
                                onTap: () =>
                                    _showNotificationSettingsSheet(context),
                              ),
                            if (widget.showChangePasswordMenu)
                              ProfileMenuItem(
                                icon: AkarIconName.lock,
                                title: 'Ubah Kata Sandi',
                                onTap: () => AppRouter.toEditProfile(context),
                              ),
                          ],
                        ),

                        const SizedBox(height: 18),

                        const ProfileSettingsSectionLabel(title: 'Pengaturan'),
                        ProfileMenuGroupCard(
                          children: [
                            ProfileMenuItem(
                              icon: ThemeModeSelectorTile.svgIconFor(
                                activeThemeMode,
                              ),
                              title: 'Tema Tampilan',
                              trailingLabel: ThemeModeSelectorTile.labelFor(
                                activeThemeMode,
                              ),
                              onTap: () =>
                                  ThemeModeSelectorTile.showSelectorSheet(
                                    context,
                                  ),
                            ),
                            ProfileMenuItem(
                              icon: AkarIconName.shield,
                              title: 'Izin Aplikasi',
                              onTap: () => ProfilePermissionsSheet.show(
                                context,
                                isOfficer: false,
                              ),
                            ),
                            ProfileMenuItem(
                              icon: AkarIconName.logout,
                              title: 'Keluar dari Akun',
                              textColor: colors.error,
                              iconColor: colors.error,
                              onTap: () => _confirmAndLogout(context),
                            ),
                          ],
                        ),

                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar(AppColorScheme colors, String name, String? profilePic) {
    final initials = name.trim().isNotEmpty
        ? name
              .trim()
              .split(' ')
              .where((w) => w.isNotEmpty)
              .map((w) => w[0])
              .take(2)
              .join()
              .toUpperCase()
        : 'W';

    return Container(
      width: 105,
      height: 105,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: colors.primaryLight,
        border: Border.all(color: colors.surface, width: 4),
        boxShadow: [
          BoxShadow(
            color: colors.shadow,
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipOval(
        child: (profilePic != null && profilePic.trim().isNotEmpty)
            ? AppNetworkImage(
                imageUrl: profilePic.trim(),
                width: 105,
                height: 105,
                fit: BoxFit.cover,
                borderRadius: BorderRadius.circular(52.5),
              )
            : Center(
                child: Text(
                  initials,
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.w800,
                    color: colors.primaryDark,
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildStatCard({
    required AppColorScheme colors,
    required String number,
    required String label,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: colors.surfaceVariant,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: colors.border, width: 1),
        ),
        child: Column(
          children: [
            Text(
              number,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: colors.textPrimary,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: colors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLinmasEntryCard(
    BuildContext context, {
    required AppColorScheme colors,
    required LinmasApplicationState appState,
    required int? userId,
  }) {
    final status = appState.application.status;
    final String pillLabel;
    final Color pillBg;
    final Color pillFg;
    switch (status) {
      case LinmasApplicationStatus.pending:
        pillLabel = 'Pending';
        pillBg = colors.warningLight;
        pillFg = colors.warningDark;
        break;
      case LinmasApplicationStatus.rejected:
        pillLabel = 'Ditolak';
        pillBg = colors.errorLight;
        pillFg = colors.errorDark;
        break;
      case LinmasApplicationStatus.approved:
        pillLabel = 'Disetujui';
        pillBg = colors.successLight;
        pillFg = colors.success;
        break;
      case LinmasApplicationStatus.none:
        pillLabel = 'Ajukan';
        pillBg = colors.primaryLight;
        pillFg = colors.primaryDark;
        break;
    }

    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: () => _openLinmasApplication(context, userId: userId),
        borderRadius: BorderRadius.circular(18),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: colors.primaryBorder, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: colors.shadow,
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.primaryLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: AkarSvgIcon(
                  AkarIconName.shield,
                  style: AkarIconStyle.bold,
                  color: colors.primaryDark,
                  cutoutColor: colors.primaryLight,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Daftar Menjadi Aslinmas',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Ajukan diri untuk ikut menjaga desa',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: pillBg,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Text(
                  pillLabel,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: pillFg,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              AkarSvgIcon(
                AkarIconName.chevronRight,
                color: colors.textMuted,
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmAndLogout(BuildContext context) async {
    int pendingCount = 0;
    if (sl.isRegistered<OfflineQueueLocalDatasource>() &&
        sl.isRegistered<AuthLocalDatasource>()) {
      try {
        final user = await sl<AuthLocalDatasource>().getUser();
        if (user != null) {
          pendingCount = await sl<OfflineQueueLocalDatasource>()
              .getPendingCount(user.id.toString());
        }
      } catch (_) {}
    }
    if (!context.mounted) return;

    final confirmed = await AppDialogs.showConfirmation(
      context,
      title: 'Keluar dari Akun',
      message: pendingCount > 0
          ? 'Masih ada $pendingCount antrean laporan yang belum tersinkronisasi. Antrean ini akan dihapus jika Anda keluar.\n\nTetap keluar?'
          : 'Apakah Anda yakin ingin keluar dari akun ini?',
      confirmText: 'Keluar',
      cancelText: 'Batal',
      isDestructive: true,
      icon: AkarIconName.logout,
    );
    if (confirmed && context.mounted) {
      context.read<AuthBloc>().add(const LogoutEvent(clearOfflineQueue: true));
    }
  }
}

typedef ProfilePage = MasyarakatProfileScreen;
