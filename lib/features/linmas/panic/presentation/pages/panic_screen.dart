import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'package:akar/core/config/web_demo_config.dart';
import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/core/widgets/app_bar_circle_button.dart';
import 'package:akar/core/widgets/app_interactive_map.dart';
import 'package:akar/core/widgets/app_page_bar.dart';
import 'package:flutter_map/flutter_map.dart' as fmap;
import 'package:latlong2/latlong.dart' as latlong;
import 'package:akar/features/linmas/panic/core/constants/panic_constants.dart';
import 'package:akar/features/linmas/panic/presentation/bloc/panic_bloc/panic_bloc.dart';

import 'package:akar/features/linmas/panic/presentation/widgets/panic_bottom_panel.dart';
import 'package:akar/features/linmas/panic/presentation/widgets/panic_dialogs.dart';
import 'package:akar/features/linmas/panic/presentation/widgets/panic_member_detail_sheet.dart';
import 'package:akar/features/linmas/panic/presentation/widgets/panic_shimmer_loading.dart';
import 'package:akar/features/linmas/panic/presentation/widgets/panic_status_banner.dart';

class PanicScreen extends StatefulWidget {
  const PanicScreen({super.key});

  @override
  State<PanicScreen> createState() => _PanicScreenState();
}

class _PanicScreenState extends State<PanicScreen> {
  GoogleMapController? _mapController;
  final fmap.MapController _webMapController = fmap.MapController();
  int _tapCount = 0;
  Timer? _tapResetTimer;
  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PanicBloc>().add(const InitPanicLocationEvent());
    });
  }

  @override
  void dispose() {
    _webMapController.dispose();
    _tapResetTimer?.cancel();
    super.dispose();
  }

  void _recenterMap(double lat, double lng) {
    if (WebDemoConfig.isEnabled) {
      _webMapController.move(latlong.LatLng(lat, lng), 16.0);
      return;
    }
    _mapController?.animateCamera(
      CameraUpdate.newLatLngZoom(LatLng(lat, lng), 16.0),
    );
  }

  void _confirmDeactivateEmergency() {
    PanicDialogs.showDeactivateEmergencyDialog(
      context,
      onConfirm: () {
        context.read<PanicBloc>().add(
          const SendPanicAlertEvent(isEmergency: false),
        );
      },
    );
  }

  void _handleEmergencyButtonTap(PanicState state) {
    if (state is PanicActionLoading) return;

    _tapResetTimer?.cancel();

    setState(() {
      _tapCount++;
    });

    if (_tapCount < 3) {
      _tapResetTimer = Timer(const Duration(seconds: 3), () {
        if (mounted) {
          setState(() {
            _tapCount = 0;
          });
        }
      });
    } else {
      _tapResetTimer?.cancel();
      setState(() {
        _tapCount = 0;
      });

      context.read<PanicBloc>().add(
        const SendPanicAlertEvent(isEmergency: true),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return BlocConsumer<PanicBloc, PanicState>(
      listener: (context, state) {
        final listenerColors = context.appColors;
        if (state is PanicActionSuccess) {
          if (state.isEmergencyActive) {
            PanicDialogs.showSuccessEmergencyDialog(
              context,
              notifiedMembersCount: state.nearbyMembers.length,
              onDismiss: () {
                _recenterMap(state.userLatitude, state.userLongitude);
              },
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Sinyal darurat (SOS) telah berhasil dinonaktifkan. Anda dalam status aman.',
                  style: TextStyle(color: listenerColors.onPrimary),
                ),
                backgroundColor: listenerColors.primary,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        } else if (state is PanicActionFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                state.errorMessage ?? 'Terjadi kesalahan',
                style: TextStyle(color: listenerColors.onErrorSolid),
              ),
              backgroundColor: listenerColors.errorSolid,
              behavior: SnackBarBehavior.floating,
            ),
          );
        } else if (state is PanicFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                state.errorMessage ?? 'Terjadi kesalahan',
                style: TextStyle(color: listenerColors.onErrorSolid),
              ),
              backgroundColor: listenerColors.errorSolid,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }

        if (state is PanicLoaded) {
          _recenterMap(state.userLatitude, state.userLongitude);
        }
      },
      builder: (context, state) {
        final bloc = context.read<PanicBloc>();
        final userLat = state.userLatitude;
        final userLng = state.userLongitude;
        final userLatLng = LatLng(userLat, userLng);

        final filteredMembers = bloc.filteredMembers;
        final filteredLeaders = bloc.filteredLeaders;

        final Set<Marker> markers = {
          Marker(
            markerId: const MarkerId('user_sos_location'),
            position: userLatLng,
            infoWindow: const InfoWindow(
              title: 'Lokasi Anda (SOS)',
              snippet: 'Titik Posisi Darurat Saya',
            ),
            icon: BitmapDescriptor.defaultMarkerWithHue(
              BitmapDescriptor.hueRed,
            ),
          ),
          ...filteredMembers.map((member) {
            return Marker(
              markerId: MarkerId(member.id),
              position: LatLng(member.latitude, member.longitude),
              infoWindow: InfoWindow(
                title: member.name,
                snippet: '${member.role} • ${member.distanceText}',
              ),
              icon: BitmapDescriptor.defaultMarkerWithHue(
                BitmapDescriptor.hueGreen,
              ),
              onTap: () {
                _mapController?.animateCamera(
                  CameraUpdate.newLatLngZoom(
                    LatLng(member.latitude, member.longitude),
                    16,
                  ),
                );
                PanicMemberDetailSheet.show(context, member);
              },
            );
          }),
          ...filteredLeaders.map((leader) {
            return Marker(
              markerId: MarkerId(leader.id),
              position: LatLng(leader.latitude, leader.longitude),
              infoWindow: InfoWindow(
                title: leader.name,
                snippet: '${leader.role} • ${leader.distanceText}',
              ),
              icon: BitmapDescriptor.defaultMarkerWithHue(
                BitmapDescriptor.hueOrange,
              ),
              onTap: () {
                _mapController?.animateCamera(
                  CameraUpdate.newLatLngZoom(
                    LatLng(leader.latitude, leader.longitude),
                    16,
                  ),
                );
                PanicMemberDetailSheet.show(context, leader, isLeader: true);
              },
            );
          }),
        };

        final circleColor = state.isEmergencyActive
            ? colors.errorSolid
            : colors.primary;

        final Set<Circle> circles = {
          Circle(
            circleId: const CircleId('sos_radius_500m'),
            center: userLatLng,
            radius: PanicConstants.defaultRadiusMeters,
            fillColor: circleColor.withValues(alpha: 0.12),
            strokeColor: circleColor,
            strokeWidth: 2,
          ),
        };

        return Scaffold(
          backgroundColor: colors.background,
          appBar: AppPageBar(
            title: 'Pusat Bantuan & SOS',
            actions: [
              AppBarCircleButton(
                icon: AkarIconName.gps,
                iconColor: colors.primaryDark,
                tooltip: 'Pusatkan Lokasi Saya',
                onPressed: () => _recenterMap(userLat, userLng),
              ),
            ],
          ),
          body: Stack(
            children: [
              AppInteractiveMap(
                googleMapKey: const ValueKey('panic_google_map'),
                padding: const EdgeInsets.only(bottom: 240.0),
                initialCenter: userLatLng,
                initialZoom: 15.5,
                webMapController: _webMapController,
                onMapCreated: (controller) {
                  _mapController = controller;
                  _recenterMap(userLat, userLng);
                },
                markers: markers,
                circles: circles,
                myLocationEnabled: true,
                myLocationButtonEnabled: false,
                zoomControlsEnabled: false,
              ),
              if (state is PanicLoading && state.nearbyMembers.isEmpty)
                const Positioned.fill(child: PanicShimmerLoading())
              else ...[
                Positioned(
                  top: 12,
                  left: 14,
                  right: 14,
                  child: PanicStatusBanner(
                    isEmergencyActive: state.isEmergencyActive,
                    activeMemberCount: filteredMembers.length,
                  ),
                ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: PanicBottomPanel(
                    fullAddress: state.fullAddress,
                    isEmergencyActive: state.isEmergencyActive,
                    isActionLoading: state is PanicActionLoading,
                    tapCount: _tapCount,
                    isExpanded: _isExpanded,
                    filteredMembers: filteredMembers,
                    filteredLeaders: filteredLeaders,
                    onToggleExpanded: () {
                      setState(() {
                        _isExpanded = !_isExpanded;
                      });
                    },
                    onEmergencyButtonPressed: () =>
                        _handleEmergencyButtonTap(state),
                    onDeactivateButtonPressed: _confirmDeactivateEmergency,
                    onMemberTapped: (member, isLeader) {
                      _recenterMap(member.latitude, member.longitude);
                      PanicMemberDetailSheet.show(
                        context,
                        member,
                        isLeader: isLeader,
                      );
                    },
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
