import 'dart:async';

import 'package:akar/core/config/web_demo_config.dart';
import 'package:akar/core/di/injection_container.dart';
import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/core/widgets/app_interactive_map.dart';
import 'package:akar/core/widgets/app_page_bar.dart';
import 'package:flutter_map/flutter_map.dart' as fmap;
import 'package:latlong2/latlong.dart' as latlong;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'package:akar/features/masyarakat/complaint/domain/entities/location_suggestion.dart';
import 'package:akar/features/masyarakat/complaint/presentation/bloc/location_picker_bloc/location_picker_bloc.dart';
import 'package:akar/features/masyarakat/complaint/presentation/widgets/location_search_bar_widget.dart';

class LocationPickerResult {
  final String address;
  final LatLng position;

  double get latitude => position.latitude;
  double get longitude => position.longitude;

  const LocationPickerResult({required this.address, required this.position});
}

class LocationPickerPage extends StatefulWidget {
  final String? initialAddress;
  final LatLng? initialPosition;
  final bool returnResultObject;

  const LocationPickerPage({
    super.key,
    this.initialAddress,
    this.initialPosition,
    this.returnResultObject = false,
  });

  static Future<String?> show(
    BuildContext context, {
    String? initialAddress,
    LatLng? initialPosition,
  }) {
    return Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (context) => BlocProvider(
          create: (_) => sl<LocationPickerBloc>()
            ..add(
              LocationPickerInitialized(
                initialPosition: initialPosition,
                initialAddress: initialAddress,
              ),
            ),
          child: LocationPickerPage(
            initialAddress: initialAddress,
            initialPosition: initialPosition,
          ),
        ),
      ),
    );
  }

  static Future<LocationPickerResult?> showWithResult(
    BuildContext context, {
    String? initialAddress,
    LatLng? initialPosition,
  }) {
    return Navigator.push<LocationPickerResult>(
      context,
      MaterialPageRoute(
        builder: (context) => BlocProvider(
          create: (_) => sl<LocationPickerBloc>()
            ..add(
              LocationPickerInitialized(
                initialPosition: initialPosition,
                initialAddress: initialAddress,
              ),
            ),
          child: LocationPickerPage(
            initialAddress: initialAddress,
            initialPosition: initialPosition,
            returnResultObject: true,
          ),
        ),
      ),
    );
  }

  @override
  State<LocationPickerPage> createState() => _LocationPickerPageState();
}

class _LocationPickerPageState extends State<LocationPickerPage> {
  final Completer<GoogleMapController> _mapController = Completer();
  final fmap.MapController _webMapController = fmap.MapController();
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  LatLng _currentMapCenter = LocationPickerState.defaultLocation;

  @override
  void dispose() {
    _webMapController.dispose();
    _searchFocusNode.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _animateToPosition(LatLng position) async {
    if (WebDemoConfig.isEnabled) {
      _webMapController.move(
        latlong.LatLng(position.latitude, position.longitude),
        17,
      );
      return;
    }
    if (_mapController.isCompleted) {
      final controller = await _mapController.future;
      controller.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(target: position, zoom: 17),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<LocationPickerBloc, LocationPickerState>(
      listenWhen: (previous, current) =>
          current.animateTarget != null ||
          previous.errorMessage != current.errorMessage,
      listener: (context, state) {
        if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              behavior: SnackBarBehavior.floating,
            ),
          );
          context.read<LocationPickerBloc>().add(
            const LocationPickerClearErrorMessage(),
          );
        }

        if (state.animateTarget != null) {
          _animateToPosition(state.animateTarget!);
          context.read<LocationPickerBloc>().add(
            const LocationPickerClearAnimateTarget(),
          );
        }
      },
      builder: (context, state) {
        final colors = context.appColors;
        const pinShadow = Colors.black; // map-overlay
        final bloc = context.read<LocationPickerBloc>();

        return Scaffold(
          backgroundColor: colors.background,
          appBar: const AppPageBar(title: 'Pilih Lokasi Kejadian'),
          body: Stack(
            children: [
              AppInteractiveMap(
                initialCenter: state.targetPosition,
                initialZoom: 16.5,
                webMapController: _webMapController,
                onMapCreated: (GoogleMapController controller) {
                  if (!_mapController.isCompleted) {
                    _mapController.complete(controller);
                  }
                },
                onCameraMove: (position) {
                  _currentMapCenter = position.target;
                  if (state.suggestions.isNotEmpty) {
                    bloc.add(const LocationPickerClearSuggestions());
                  }
                },
                onCameraIdle: () {
                  bloc.add(LocationPickerCameraIdle(_currentMapCenter));
                },
                myLocationEnabled: true,
                myLocationButtonEnabled: false,
                zoomControlsEnabled: false,
                compassEnabled: true,
                mapToolbarEnabled: false,
              ),

              Positioned(
                top: 16,
                left: 16,
                right: 16,
                child: LocationSearchBarWidget(
                  controller: _searchController,
                  focusNode: _searchFocusNode,
                  isSearching: state.isSearching,
                  isLoadingSuggestions: state.isLoadingSuggestions,
                  suggestions: state.suggestions,
                  onChanged: (query) =>
                      bloc.add(LocationPickerSearchTextChanged(query)),
                  onSubmitted: (query) =>
                      bloc.add(LocationPickerSearchLocation(query)),
                  onSelectSuggestion: (LocationSuggestion suggestion) {
                    FocusScope.of(context).unfocus();
                    _searchController.text = suggestion.displayName;
                    bloc.add(LocationPickerSuggestionSelected(suggestion));
                  },
                  onClear: () {
                    _searchController.clear();
                    bloc.add(const LocationPickerClearSuggestions());
                  },
                ),
              ),

              Center(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 38),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: colors.errorSolid,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: colors.errorSolid.withValues(alpha: 0.4),
                              blurRadius: 12,
                              spreadRadius: 2,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: AkarSvgIcon(
                          AkarIconName.mapPin,
                          style: AkarIconStyle.bold,
                          color: colors.onErrorSolid,
                          cutoutColor: colors.errorSolid,
                          size: 28,
                        ),
                      ),
                      Container(
                        width: 4,
                        height: 10,
                        decoration: BoxDecoration(
                          color: colors.errorSolid,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      Container(
                        width: 14,
                        height: 5,
                        decoration: BoxDecoration(
                          color: pinShadow.withValues(alpha: 0.25),
                          borderRadius: const BorderRadius.all(
                            Radius.elliptical(14, 5),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              Positioned(
                right: 16,
                bottom: 250,
                child: FloatingActionButton(
                  heroTag: 'recenter_gps_fab',
                  onPressed: state.isLocatingUser
                      ? null
                      : () => bloc.add(
                          const LocationPickerDetermineUserPosition(),
                        ),
                  backgroundColor: colors.surface,
                  elevation: 4,
                  child: state.isLocatingUser
                      ? SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              colors.primary,
                            ),
                          ),
                        )
                      : AkarSvgIcon(
                          AkarIconName.gps,
                          color: colors.primary,
                          size: 22,
                        ),
                ),
              ),

              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: colors.shadow,
                        blurRadius: 16,
                        offset: const Offset(0, -4),
                      ),
                    ],
                  ),
                  child: SafeArea(
                    top: false,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: colors.infoLight,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  AkarSvgIcon(
                                    AkarIconName.mapPin,
                                    size: 14,
                                    color: colors.info,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Lokasi Terpilih',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: colors.info,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Spacer(),
                            if (state.isLoadingAddress)
                              SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    colors.info,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          state.selectedAddress,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w600,
                            color: colors.textPrimary,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 18),
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            onPressed: state.isLoadingAddress
                                ? null
                                : () {
                                    if (widget.returnResultObject) {
                                      Navigator.pop(
                                        context,
                                        LocationPickerResult(
                                          address: state.selectedAddress,
                                          position: state.targetPosition,
                                        ),
                                      );
                                    } else {
                                      Navigator.pop(
                                        context,
                                        state.selectedAddress,
                                      );
                                    }
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: colors.primary,
                              foregroundColor: colors.onPrimary,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: const Text(
                              'Gunakan Lokasi Ini',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
