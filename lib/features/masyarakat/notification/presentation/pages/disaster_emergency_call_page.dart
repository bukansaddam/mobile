import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:akar/core/di/injection_container.dart';
import 'package:akar/core/services/audio_alarm_service.dart';
import 'package:akar/core/services/disaster_alert_service.dart';
import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/utils/app_logger.dart';

typedef DisasterEmergencyCallPage = DisasterEmergencyWarningPage;
typedef MemberEmergencyCallPage = DisasterEmergencyWarningPage;

class DisasterEmergencyWarningPage extends StatefulWidget {
  final DisasterAlertEvent event;

  const DisasterEmergencyWarningPage({super.key, required this.event});

  static Future<void> show(BuildContext context, DisasterAlertEvent event) {
    return Navigator.of(context, rootNavigator: true).push<void>(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            DisasterEmergencyWarningPage(event: event),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.92, end: 1.0).animate(
                CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
              ),
              child: child,
            ),
          );
        },
        fullscreenDialog: true,
      ),
    );
  }

  @override
  State<DisasterEmergencyWarningPage> createState() =>
      _DisasterEmergencyWarningPageState();
}

class _DisasterEmergencyWarningPageState
    extends State<DisasterEmergencyWarningPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _waveAnimation;
  bool _isRinging = true;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: Color(0xFF0F172A), // media-overlay
      ),
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(begin: 0.95, end: 1.08).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _waveAnimation = Tween<double>(
      begin: 1.0,
      end: 1.35,
    ).animate(CurvedAnimation(parent: _pulseController, curve: Curves.easeOut));

    _isRinging = sl<AudioAlarmService>().isPlaying;
  }

  @override
  void dispose() {
    sl<DisasterAlertService>().dismissAlarm();
    _pulseController.dispose();
    super.dispose();
  }

  void _toggleMute() {
    setState(() {
      if (_isRinging) {
        sl<AudioAlarmService>().stopAlarm();
        _isRinging = false;
      } else {
        sl<AudioAlarmService>().startEmergencyAlarm();
        _isRinging = true;
      }
    });
  }

  void _dismissCall() {
    sl<AudioAlarmService>().stopAlarm();
    sl<DisasterAlertService>().dismissAlarm();
    Navigator.of(context).pop();
  }

  Future<void> _acceptCall() async {
    sl<AudioAlarmService>().stopAlarm();
    sl<DisasterAlertService>().dismissAlarm();

    final lat = widget.event.latitude;
    final lng = widget.event.longitude;

    if (lat != null && lng != null && (lat != 0.0 || lng != 0.0)) {
      final uri = Uri.parse(
        'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng',
      );
      try {
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        }
      } catch (e) {
        AppLogger.w('Error launching maps: $e');
      }
    }

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _openWhatsApp() async {
    final phone = widget.event.senderPhone;
    if (phone == null || phone.isEmpty) return;

    var cleanPhone = phone.replaceAll(RegExp(r'[^0-9]'), '');
    if (cleanPhone.startsWith('0')) {
      cleanPhone = '62${cleanPhone.substring(1)}';
    }

    final name = widget.event.senderName ?? 'Rekan';
    final text = Uri.encodeComponent(
      'Halo $name, saya menerima sinyal darurat SOS Anda. Posisi saya segera merapat ke lokasi Anda.',
    );
    final uri = Uri.parse('https://wa.me/$cleanPhone?text=$text');

    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      AppLogger.w('Error launching WhatsApp: $e');
    }
  }

  Future<void> _openDialer() async {
    final phone = widget.event.senderPhone;
    if (phone == null || phone.isEmpty) return;

    final cleanPhone = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    final uri = Uri.parse('tel:$cleanPhone');

    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      }
    } catch (e) {
      AppLogger.w('Error launching phone dialer: $e');
    }
  }

  void _showContactOptions() {
    final colors = context.appColors;
    showModalBottomSheet(
      context: context,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        final sheetColors = ctx.appColors;
        final phone = widget.event.senderPhone ?? '';
        return Material(
          color: sheetColors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Hubungi Pemanggil (${widget.event.senderName ?? "Anggota"})',
                    style: TextStyle(
                      color: sheetColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    phone,
                    style: TextStyle(
                      color: sheetColors.textMuted,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 20),
                  ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: sheetColors.successLight,
                        shape: BoxShape.circle,
                      ),
                      child: AkarSvgIcon(
                        AkarIconName.chat,
                        color: sheetColors.success,
                        size: 24,
                      ),
                    ),
                    title: Text(
                      'Chat via WhatsApp',
                      style: TextStyle(
                        color: sheetColors.textPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      'Kirim konfirmasi respon cepat',
                      style: TextStyle(
                        color: sheetColors.textMuted,
                        fontSize: 12,
                      ),
                    ),
                    onTap: () {
                      Navigator.pop(ctx);
                      _openWhatsApp();
                    },
                  ),
                  ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: sheetColors.infoLight,
                        shape: BoxShape.circle,
                      ),
                      child: AkarSvgIcon(
                        AkarIconName.phone,
                        color: sheetColors.info,
                        size: 24,
                      ),
                    ),
                    title: Text(
                      'Panggil Telepon Langsung',
                      style: TextStyle(
                        color: sheetColors.textPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      'Panggilan suara biasa (GSM)',
                      style: TextStyle(
                        color: sheetColors.textMuted,
                        fontSize: 12,
                      ),
                    ),
                    onTap: () {
                      Navigator.pop(ctx);
                      _openDialer();
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    const hudWhite = Colors.white; // media-overlay
    const hudDarkCard = Color(0xFF1E293B); // media-overlay
    const hudMutedBg = Color(0xFF334155); // media-overlay
    const hudCrimsonBg = Color(0xFF7F1D1D); // media-overlay
    final callerName =
        widget.event.senderName ??
        widget.event.title.replaceAll('🚨', '').trim();
    final phone = widget.event.senderPhone;
    final locationText = widget.event.location;

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: const Color(0xFF0F172A), // media-overlay
        body: Stack(
          fit: StackFit.expand,
          children: [
            AnimatedBuilder(
              animation: _pulseController,
              builder: (context, child) {
                return Container(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(0, -0.3),
                      radius: 1.2 + (_pulseController.value * 0.25),
                      colors: [
                        colors.errorSolid.withAlpha(
                          (150 + (_pulseController.value * 70)).toInt(),
                        ),
                        hudCrimsonBg.withAlpha(200),
                        const Color(0xFF0F172A), // media-overlay
                      ],
                      stops: const [0.0, 0.55, 1.0],
                    ),
                  ),
                );
              },
            ),

            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 10),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: colors.errorSolid,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: colors.errorSolid.withAlpha(160),
                            blurRadius: 18,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Text(
                        'PANGGILAN DARURAT SOS ANGGOTA',
                        style: TextStyle(
                          color: colors.onErrorSolid,
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),

                    const Spacer(flex: 1),

                    AnimatedBuilder(
                      animation: _pulseController,
                      builder: (context, child) {
                        return Stack(
                          alignment: Alignment.center,
                          children: [
                            Transform.scale(
                              scale: _waveAnimation.value,
                              child: Container(
                                width: 140,
                                height: 140,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: colors.errorSolid.withAlpha(
                                      (120 * (1 - _pulseController.value))
                                          .toInt(),
                                    ),
                                    width: 3,
                                  ),
                                ),
                              ),
                            ),
                            Container(
                              width: 130,
                              height: 130,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: hudWhite.withAlpha(20),
                                border: Border.all(
                                  color: hudWhite.withAlpha(80),
                                  width: 2,
                                ),
                              ),
                            ),
                            ScaleTransition(
                              scale: _scaleAnimation,
                              child: Container(
                                width: 100,
                                height: 100,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: colors.errorSolid,
                                  boxShadow: [
                                    BoxShadow(
                                      color: colors.errorSolid.withAlpha(200),
                                      blurRadius: 35,
                                      spreadRadius: 8,
                                    ),
                                  ],
                                ),
                                child: AkarSvgIcon(
                                  AkarIconName.mapPin,
                                  style: AkarIconStyle.bold,
                                  color: colors.onErrorSolid,
                                  cutoutColor: colors.errorSolid,
                                  size: 54,
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),

                    const SizedBox(height: 20),

                    Text(
                      callerName.isNotEmpty ? callerName : 'Anggota / Petugas',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white, // media-overlay
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.2,
                        height: 1.2,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(25), // media-overlay
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.white.withAlpha(50), // media-overlay
                        ),
                      ),
                      child: Text(
                        phone != null && phone.isNotEmpty
                            ? '📞 $phone'
                            : 'Petugas / Anggota Aslinmas',
                        style: const TextStyle(
                          color: Color(0xFFF1F5F9), // media-overlay
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),

                    const Spacer(flex: 1),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: hudDarkCard.withAlpha(230),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color(0xFF334155), // media-overlay
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha(80), // media-overlay
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              AkarSvgIcon(
                                AkarIconName.mapPin,
                                color: colors.errorSolid,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'Titik Lokasi Pemanggil:',
                                style: TextStyle(
                                  color: Color(0xFF94A3B8), // media-overlay
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            locationText.isNotEmpty
                                ? locationText
                                : 'Lokasi pemanggil sedang diproses',
                            style: const TextStyle(
                              color: Colors.white, // media-overlay
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: _isRinging
                            ? colors.errorSolid.withAlpha(35)
                            : hudMutedBg.withAlpha(80),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: _isRinging
                              ? colors.errorSolid.withAlpha(120)
                              : const Color(0xFF475569), // media-overlay
                        ),
                      ),
                      child: Row(
                        children: [
                          AkarSvgIcon(
                            _isRinging
                                ? AkarIconName.volume
                                : AkarIconName.volumeOff,
                            color: _isRinging
                                ? colors.errorSolid
                                : const Color(0xFF94A3B8), // media-overlay
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _isRinging
                                  ? 'Sirine darurat berdering...'
                                  : 'Sirine dimatikan',
                              style: TextStyle(
                                color: _isRinging
                                    ? const Color(0xFFFCA5A5) // media-overlay
                                    : const Color(0xFF94A3B8), // media-overlay
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          TextButton.icon(
                            onPressed: _toggleMute,
                            icon: AkarSvgIcon(
                              _isRinging
                                  ? AkarIconName.volumeOff
                                  : AkarIconName.volume,
                              size: 16,
                              color: Colors.white, // media-overlay
                            ),
                            label: Text(
                              _isRinging ? 'Mute' : 'Bunyikan',
                              style: const TextStyle(
                                color: Colors.white, // media-overlay
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            style: TextButton.styleFrom(
                              backgroundColor: hudWhite.withAlpha(25),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const Spacer(flex: 1),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildCallActionButton(
                          icon: AkarIconName.close,
                          label: 'Tolak',
                          color: colors.errorSolid,
                          iconColor: colors.onErrorSolid,
                          onTap: _dismissCall,
                        ),

                        if (phone != null && phone.isNotEmpty)
                          _buildCallActionButton(
                            icon: AkarIconName.chat,
                            label: 'Hubungi',
                            color: colors.info,
                            iconColor: colors.isDark
                                ? colors.onSecondary
                                : colors.surface,
                            onTap: _showContactOptions,
                          ),

                        _buildCallActionButton(
                          icon: AkarIconName.navigation,
                          label: 'Terima & Rute',
                          color: colors.primary,
                          iconColor: colors.onPrimary,
                          onTap: _acceptCall,
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCallActionButton({
    required AkarIconName icon,
    required String label,
    required Color color,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
            width: 68,
            height: 68,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
              boxShadow: [
                BoxShadow(
                  color: color.withAlpha(160),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: AkarSvgIcon(icon, color: iconColor, size: 28),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white, // media-overlay
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
