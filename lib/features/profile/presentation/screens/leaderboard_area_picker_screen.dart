import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:wanderly/core/services/location_service.dart';
import 'package:wanderly/core/theme/stitch_theme.dart';
import 'package:wanderly/features/profile/presentation/providers/leaderboard_provider.dart';

class LeaderboardAreaPickerScreen extends ConsumerStatefulWidget {
  const LeaderboardAreaPickerScreen({super.key});

  @override
  ConsumerState<LeaderboardAreaPickerScreen> createState() =>
      _LeaderboardAreaPickerScreenState();
}

class _LeaderboardAreaPickerScreenState
    extends ConsumerState<LeaderboardAreaPickerScreen> {
  GoogleMapController? _controller;
  LatLng? _center;
  double _zoom = 14.5;
  double _radiusKm = 2;
  String _label = 'Custom area';

  @override
  void initState() {
    super.initState();
    final area = ref.read(leaderboardAreaProvider);
    if (area != null) {
      _center = area.center;
      _radiusKm = area.radiusKm;
      _label = area.label.isNotEmpty ? area.label : 'Custom area';
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  void _updateRadius(BuildContext context, LatLng center, double zoom) {
    final size = MediaQuery.of(context).size;
    final shortest = math.min(size.width, size.height);
    final metersPerPixel = 156543.03392 *
        math.cos(center.latitude * math.pi / 180) /
        math.pow(2, zoom);
    final radiusMeters = metersPerPixel * (shortest / 2);
    setState(() => _radiusKm = radiusMeters / 1000);
  }

  Future<void> _useMyLocation() async {
    final pos = ref.read(userLocationProvider).valueOrNull;
    if (pos == null) return;
    final loc = LatLng(pos.latitude, pos.longitude);
    setState(() {
      _center = loc;
      _label = 'Near Me';
    });
    await _controller?.animateCamera(CameraUpdate.newLatLngZoom(loc, 15));
  }

  void _confirmArea() {
    final center = _center;
    if (center == null) return;
    ref.read(leaderboardAreaProvider.notifier).state = LeaderboardArea(
      center: center,
      radiusKm: _radiusKm.clamp(0.5, 10),
      label: _label,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final pos = ref.watch(userLocationProvider).valueOrNull;
    final fallback = pos != null
        ? LatLng(pos.latitude, pos.longitude)
        : const LatLng(30.0444, 31.2357);
    final mapCenter = _center ?? fallback;
    _center ??= mapCenter;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        title: const Text('Choose area'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: WanderlySpacing.lg),
                child: ClipRRect(
                  borderRadius: WanderlyRadius.large,
                  child: Stack(
                    children: [
                      GoogleMap(
                        initialCameraPosition: CameraPosition(
                          target: mapCenter,
                          zoom: _zoom,
                        ),
                        myLocationEnabled: true,
                        myLocationButtonEnabled: false,
                        zoomControlsEnabled: false,
                        onMapCreated: (c) {
                          _controller = c;
                          _updateRadius(context, mapCenter, _zoom);
                        },
                        onCameraMove: (pos) {
                          _center = pos.target;
                          _zoom = pos.zoom;
                          _label = 'Custom area';
                          _updateRadius(context, pos.target, pos.zoom);
                        },
                      ),
                      Center(
                        child: Icon(
                          Icons.location_on_rounded,
                          color: cs.primary,
                          size: 32,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                WanderlySpacing.lg,
                WanderlySpacing.md,
                WanderlySpacing.lg,
                WanderlySpacing.lg,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Radius: ${_radiusKm.toStringAsFixed(1)} km',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _useMyLocation,
                    icon: const Icon(Icons.my_location_rounded, size: 16),
                    label: const Text('Use my location'),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                WanderlySpacing.lg,
                0,
                WanderlySpacing.lg,
                WanderlySpacing.lg,
              ),
              child: FilledButton.icon(
                onPressed: _confirmArea,
                icon: const Icon(Icons.check_rounded, size: 18),
                label: const Text('Apply area'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
