import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:wanderly/core/theme/stitch_theme.dart';
import 'package:wanderly/features/maps/presentation/providers/category_filter_provider.dart';
import 'package:wanderly/features/maps/presentation/providers/map_interaction_provider.dart';
import 'package:wanderly/features/maps/presentation/screens/add_place_screen.dart';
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
  bool _isOffCenter = false;

  // Shown before the user's real location arrives (Cairo city centre).
  static const _defaultCamera = CameraPosition(
    target: LatLng(30.0444, 31.2357),
    zoom: 13,
  );

  @override
  void initState() {
    super.initState();
    _initLocation();
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  Future<void> _initLocation() async {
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
    setState(() => _userLocation = loc);
    _mapController?.animateCamera(CameraUpdate.newLatLngZoom(loc, 14));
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
    if (_userLocation == null) return;
    final distance = Geolocator.distanceBetween(
      _userLocation!.latitude,
      _userLocation!.longitude,
      position.target.latitude,
      position.target.longitude,
    );
    final offCenter = distance > 300;
    if (offCenter != _isOffCenter) {
      setState(() => _isOffCenter = offCenter);
    }
  }

  Future<void> _recenter() async {
    if (_userLocation == null || _mapController == null) return;
    await _mapController!.animateCamera(
      CameraUpdate.newLatLngZoom(_userLocation!, 14),
    );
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
            markers: placesAsync.maybeWhen(
              data: _buildMarkers,
              orElse: () => const {},
            ),
          ),

          // ── Category filter bar ───────────────────────────────────────
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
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
                          padding:
                              const EdgeInsets.only(right: WanderlySpacing.sm),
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
            ),
          ),

          // ── Recenter FAB — fades in when user pans > 300 m away ──────
          Positioned(
            bottom: WanderlySpacing.xxl,
            right: WanderlySpacing.lg,
            child: IgnorePointer(
              ignoring: !_isOffCenter,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 200),
                opacity: _isOffCenter ? 1.0 : 0.0,
                child: FloatingActionButton.small(
                  heroTag: 'recenter',
                  onPressed: _recenter,
                  backgroundColor: cs.surface,
                  foregroundColor: cs.primary,
                  elevation: 2,
                  child: const Icon(Icons.my_location_rounded),
                ),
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
