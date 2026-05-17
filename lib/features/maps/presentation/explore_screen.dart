import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:wanderly/core/theme/stitch_theme.dart';
import 'package:wanderly/features/maps/data/place_repository.dart';
import 'package:wanderly/features/maps/presentation/providers/category_filter_provider.dart';
import 'package:wanderly/features/maps/presentation/providers/map_interaction_provider.dart';
import 'package:wanderly/features/maps/presentation/screens/add_place_screen.dart';
import 'package:wanderly/features/maps/presentation/screens/search_screen.dart';
import 'package:wanderly/features/maps/presentation/widgets/place_details_sheet.dart';
import 'package:wanderly/shared/models/place_model.dart';

class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  GoogleMapController? _mapController;
  LatLng? _userLocation;
  LatLng? _cameraTarget;
  double _cameraZoom = _defaultCamera.zoom;
  Timer? _loadAreaTimer;
  bool _showLoadArea = false;

  static const double _loadAreaMinZoom = 14.5;

  // Shown before the user's real location arrives (Cairo city centre).
  static const _defaultCamera = CameraPosition(
    target: LatLng(30.0444, 31.2357),
    zoom: 13,
  );

  @override
  void initState() {
    super.initState();
    _setNearMe();
  }

  @override
  void dispose() {
    _loadAreaTimer?.cancel();
    _mapController?.dispose();
    super.dispose();
  }

  Future<void> _setNearMe() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return;
    }

    final pos = await Geolocator.getCurrentPosition();
    if (!mounted) return;

    final loc = LatLng(pos.latitude, pos.longitude);
    _loadAreaAt(loc, zoomTo: true);
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
    if (_userLocation != null) {
      controller.animateCamera(
        CameraUpdate.newLatLngZoom(_userLocation!, 14),
      );
    }
  }

  void _onCameraMove(CameraPosition position) {
    _cameraTarget = position.target;
    _cameraZoom = position.zoom;
  }

  void _onCameraIdle() {
    _loadAreaTimer?.cancel();
    _loadAreaTimer = Timer(const Duration(milliseconds: 900), () {
      final target = _cameraTarget;
      if (target == null || !mounted) return;
      final center = ref.read(nearbyCenterProvider);
      if (center == null) return;
      if (_cameraZoom < _loadAreaMinZoom) {
        if (_showLoadArea) setState(() => _showLoadArea = false);
        return;
      }
      final distance = Geolocator.distanceBetween(
        center.latitude,
        center.longitude,
        target.latitude,
        target.longitude,
      );
      if (distance > 400) {
        setState(() => _showLoadArea = true);
      }
    });
  }

  Future<void> _recenter() async => _setNearMe();

  Future<void> _loadAreaAt(LatLng target, {bool zoomTo = false}) async {
    setState(() {
      _userLocation = target;
      _showLoadArea = false;
    });
    ref.read(nearbyCenterProvider.notifier).state = target;
    if (zoomTo && _mapController != null) {
      await _mapController!.animateCamera(
        CameraUpdate.newLatLngZoom(target, 16),
      );
    }
  }

  void _onMarkerTapped(PlaceModel place) {
    _mapController?.animateCamera(
      CameraUpdate.newLatLng(LatLng(place.lat, place.lng)),
    );
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(WanderlyRadius.xl),
        ),
      ),
      builder: (_) => PlaceDetailsSheet(place: place),
    );
  }

  Set<Marker> _buildMarkers(List<PlaceModel> places) {
    return {
      for (final place in places)
        Marker(
          markerId: MarkerId(place.id),
          position: LatLng(place.lat, place.lng),
          infoWindow: InfoWindow.noText,
          onTap: () => _onMarkerTapped(place),
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final placesAsync = ref.watch(placesProvider);
    final selectedCategory = ref.watch(categoryFilterProvider);
    final cs = Theme.of(context).colorScheme;

    // React to a place selected from the Search tab: animate the camera and
    // open the details sheet, then clear the signal.
    ref.listen<PlaceModel?>(selectedPlaceProvider, (_, place) {
      if (place == null) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _onMarkerTapped(place);
        ref.read(selectedPlaceProvider.notifier).state = null;
      });
    });

    return Scaffold(
      body: Stack(
        children: [
          // ── Map ──────────────────────────────────────────────────────────
          GoogleMap(
            initialCameraPosition: _defaultCamera,
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            onMapCreated: _onMapCreated,
            onCameraMove: _onCameraMove,
            onCameraIdle: _onCameraIdle,
            markers: placesAsync.maybeWhen(
              data: _buildMarkers,
              orElse: () => const {},
            ),
          ),

          // ── Search bar + Category filter bar ─────────────────────────
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      WanderlySpacing.lg,
                      WanderlySpacing.sm,
                      WanderlySpacing.lg,
                      WanderlySpacing.sm,
                    ),
                    child: InkWell(
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const SearchScreen(),
                        ),
                      ),
                      borderRadius: WanderlyRadius.large,
                      child: Ink(
                        padding: const EdgeInsets.symmetric(
                          horizontal: WanderlySpacing.lg,
                          vertical: WanderlySpacing.md,
                        ),
                        decoration: BoxDecoration(
                          color: cs.surfaceContainerLowest,
                          borderRadius: WanderlyRadius.large,
                          boxShadow: [
                            BoxShadow(
                              color: WanderlyColors.shadow.withAlpha(20),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.search_rounded,
                                size: 20, color: cs.onSurfaceVariant),
                            const SizedBox(width: WanderlySpacing.sm),
                            Text(
                              'Search places...',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(color: cs.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: WanderlySpacing.sm,
                    ),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(
                        horizontal: WanderlySpacing.lg,
                      ),
                      child: Row(
                        children: [
                          for (final cat in kCategories)
                            Padding(
                              padding: const EdgeInsets.only(
                                  right: WanderlySpacing.sm),
                              child: _CategoryPill(
                                label: cat,
                                selected: cat == selectedCategory,
                                onTap: () => ref
                                    .read(categoryFilterProvider.notifier)
                                    .set(cat),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Near me FAB — centers map + reloads nearby places ────────
          Positioned(
            bottom: WanderlySpacing.xxl,
            right: WanderlySpacing.lg,
            child: FloatingActionButton.extended(
              heroTag: 'near_me',
              onPressed: _recenter,
              backgroundColor: cs.primary,
              foregroundColor: cs.onPrimary,
              elevation: 2,
              icon: const Icon(Icons.near_me_rounded, size: 18),
              label: const Text('Near Me'),
            ),
          ),

          if (_showLoadArea)
            Positioned(
              bottom: WanderlySpacing.xxxl + WanderlySpacing.lg,
              left: 0,
              right: 0,
              child: Center(
                child: FilledButton.icon(
                  onPressed: () {
                    final target = _cameraTarget ?? _userLocation;
                    if (target != null) {
                      _loadAreaAt(target);
                    }
                  },
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text('Load this area'),
                ),
              ),
            ),

          // ── Add place FAB ─────────────────────────────────────────────
          Positioned(
            bottom: WanderlySpacing.xxl,
            left: WanderlySpacing.lg,
            child: FloatingActionButton.small(
              heroTag: 'add_place',
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const AddPlaceScreen(),
                ),
              ),
              backgroundColor: cs.primaryContainer,
              foregroundColor: cs.onPrimaryContainer,
              elevation: 2,
              child: const Icon(Icons.add_rounded),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryPill extends StatelessWidget {
  const _CategoryPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(
          horizontal: WanderlySpacing.lg,
          vertical: WanderlySpacing.sm,
        ),
        decoration: BoxDecoration(
          color: selected ? cs.primary : cs.surface,
          borderRadius: WanderlyRadius.pill,
          boxShadow: [
            BoxShadow(
              color: WanderlyColors.shadow.withAlpha(20),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          label,
          style: tt.labelMedium?.copyWith(
            color: selected ? cs.onPrimary : cs.onSurface,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
