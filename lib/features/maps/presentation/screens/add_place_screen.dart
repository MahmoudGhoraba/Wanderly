import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:wanderly/core/services/ranking_service.dart';
import 'package:wanderly/core/services/supabase_storage_service.dart';
import 'package:wanderly/core/theme/stitch_theme.dart';
import 'package:wanderly/core/utils/geohash_utils.dart';
import 'package:wanderly/features/maps/data/place_repository.dart';
import 'package:wanderly/features/monetization/presentation/screens/premium_upgrade_screen.dart';
import 'package:wanderly/features/profile/presentation/providers/user_provider.dart';
import 'package:wanderly/shared/models/place_model.dart';
import 'package:wanderly/shared/widgets/wanderly_button.dart';
import 'package:wanderly/shared/widgets/wanderly_input.dart';

class AddPlaceScreen extends ConsumerStatefulWidget {
  const AddPlaceScreen({super.key, this.place});

  final PlaceModel? place;

  @override
  ConsumerState<AddPlaceScreen> createState() => _AddPlaceScreenState();
}

class _AddPlaceScreenState extends ConsumerState<AddPlaceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _tipController = TextEditingController();

  String _category = 'Outdoor';
  String _budgetRange = '€€';
  double _rating = 4.0;
  double? _lat;
  double? _lng;
  XFile? _pickedImage;
  String? _existingImageUrl;
  bool _isSubmitting = false;
  bool _isLocating = false;
  final List<String> _tips = [];
  bool _isEditing = false;

  static const _categories = [
    'Outdoor',
    'Parks',
    'Historic',
    'Museums',
    'Food',
    'Cafes',
    'Restaurants',
    'Shopping',
    'Nightlife',
    'Beaches',
    'Nature',
    'Landmarks',
    'Viewpoints',
    'Adventure',
    'Family',
  ];

  final _budgets = [
    {'label': 'Budget', 'value': '€'},
    {'label': 'Moderate', 'value': '€€'},
    {'label': 'Premium', 'value': '€€€'},
  ];

  @override
  void initState() {
    super.initState();
    final place = widget.place;
    if (place != null) {
      _isEditing = true;
      _nameController.text = place.name;
      _descriptionController.text = place.description;
        _category = _categories.contains(place.category)
          ? place.category
          : _categories.first;
      _budgetRange = place.budgetRange.isNotEmpty ? place.budgetRange : '€€';
      _rating = place.rating;
      _lat = place.lat;
      _lng = place.lng;
      _existingImageUrl = place.imageUrl;
      _tips
        ..clear()
        ..addAll(place.tips);
    } else {
      _category = _categories.first;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _tipController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final image = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (image != null && mounted) setState(() => _pickedImage = image);
  }

  Future<void> _useCurrentLocation() async {
    setState(() => _isLocating = true);
    try {
      LocationPermission perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Location permission denied.')),
          );
        }
        return;
      }
      final pos = await Geolocator.getCurrentPosition();
      if (mounted) {
        setState(() {
          _lat = pos.latitude;
          _lng = pos.longitude;
        });
      }
    } finally {
      if (mounted) setState(() => _isLocating = false);
    }
  }

  void _showLimitDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: WanderlyRadius.large),
        title: const Text('Place Limit Reached'),
        content: const Text(
          'Free accounts can add up to 3 places.\n'
          'Upgrade to Premium for unlimited contributions.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => const PremiumUpgradeScreen(),
              ));
            },
            child: const Text('Upgrade'),
          ),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_lat == null || _lng == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please set the place location first.')),
      );
      return;
    }

    final user = ref.read(currentUserProvider).valueOrNull;
    if (user != null && !user.isPremium) {
      final allPlaces = ref.read(rawPlacesProvider).valueOrNull ?? [];
      final userPlaceCount =
          allPlaces.where((p) => p.creatorUid == user.uid).length;
      if (userPlaceCount >= 3) {
        _showLimitDialog();
        return;
      }
    }

    setState(() => _isSubmitting = true);
    try {
      String? imageUrl = _existingImageUrl;
      if (_pickedImage != null) {
        imageUrl = await ref
            .read(supabaseStorageServiceProvider)
            .uploadPlaceImage(_pickedImage!);
      }

      final geohash = GeoHashUtils.encode(
        _lat!,
        _lng!,
        precision: 5,
      );
      final place = PlaceModel(
        id: widget.place?.id ?? '',
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        lat: _lat!,
        lng: _lng!,
        geohash: geohash,
        category: _category,
        rating: _rating,
        imageUrl: imageUrl,
        creatorUid: widget.place?.creatorUid ?? user?.uid,
        budgetRange: _budgetRange,
        tips: _tips,
      );

      if (_isEditing) {
        await ref.read(placeRepositoryProvider).updatePlace(place);
      } else {
        await ref.read(placeRepositoryProvider).addPlace(place);
        if (user != null) {
          await ref.read(rankingServiceProvider).recordPlaceAdded(user.uid);
        }
      }

      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to add place: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _addTip() {
    final text = _tipController.text.trim();
    if (text.isNotEmpty) {
      setState(() {
        _tips.add(text);
        _tipController.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit Place' : 'Add a Place')),
      body: Stack(
        children: [
          Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(WanderlySpacing.lg),
              children: [
                _ImagePickerTile(
                  image: _pickedImage,
                  imageUrl: _existingImageUrl,
                  onTap: _pickImage,
                ),
                const SizedBox(height: WanderlySpacing.lg),

                WanderlyInput(
                  label: 'Place Name',
                  hint: 'e.g. Al-Azhar Park',
                  controller: _nameController,
                  prefixIcon: Icons.place_rounded,
                  textInputAction: TextInputAction.next,
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Name is required'
                      : null,
                ),
                const SizedBox(height: WanderlySpacing.lg),

                TextFormField(
                  controller: _descriptionController,
                  maxLines: 3,
                  textInputAction: TextInputAction.newline,
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Description is required'
                      : null,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    hintText: 'What makes this place special?',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: WanderlySpacing.lg),

                DropdownButtonFormField<String>(
                  initialValue: _category,
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    prefixIcon: Icon(Icons.category_rounded),
                  ),
                  items: _categories
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: _isSubmitting
                      ? null
                      : (v) {
                          if (v != null) setState(() => _category = v);
                        },
                ),
                const SizedBox(height: WanderlySpacing.xxl),

                Text('Budget Range', style: tt.titleSmall),
                const SizedBox(height: WanderlySpacing.sm),
                Row(
                  children: _budgets.map((b) {
                    final isSelected = _budgetRange == b['value'];
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: InkWell(
                          onTap: () => setState(() => _budgetRange = b['value']!),
                          borderRadius: WanderlyRadius.medium,
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: WanderlySpacing.md),
                            decoration: BoxDecoration(
                              color: isSelected ? cs.primary : cs.surfaceContainerLowest,
                              borderRadius: WanderlyRadius.medium,
                              border: Border.all(
                                color: isSelected ? cs.primary : cs.outlineVariant.withAlpha(50),
                              ),
                            ),
                            child: Column(
                              children: [
                                Text(b['value']!,
                                    style: tt.titleMedium?.copyWith(
                                      color: isSelected ? cs.onPrimary : cs.onSurface,
                                      fontWeight: FontWeight.bold,
                                    )),
                                Text(b['label']!,
                                    style: tt.labelSmall?.copyWith(
                                      color: isSelected ? cs.onPrimary.withAlpha(200) : cs.onSurfaceVariant,
                                    )),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: WanderlySpacing.xxl),

                Text('Local Tips', style: tt.titleSmall),
                const SizedBox(height: WanderlySpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _tipController,
                        decoration: const InputDecoration(
                          hintText: 'Add a tip (e.g. Best visited at sunset)',
                        ),
                      ),
                    ),
                    const SizedBox(width: WanderlySpacing.sm),
                    IconButton.filled(
                      onPressed: _addTip,
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
                if (_tips.isNotEmpty) ...[
                  const SizedBox(height: WanderlySpacing.sm),
                  ..._tips.map((tip) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          children: [
                            const Icon(Icons.check_circle, size: 16, color: Colors.green),
                            const SizedBox(width: 8),
                            Expanded(child: Text(tip, style: tt.bodyMedium)),
                            IconButton(
                              icon: const Icon(Icons.close, size: 16),
                              onPressed: () => setState(() => _tips.remove(tip)),
                            ),
                          ],
                        ),
                      )),
                ],
                const SizedBox(height: WanderlySpacing.xxl),

                _RatingRow(
                  rating: _rating,
                  onChanged: _isSubmitting
                      ? null
                      : (v) => setState(() => _rating = v),
                ),
                const SizedBox(height: WanderlySpacing.lg),

                _LocationTile(
                  lat: _lat,
                  lng: _lng,
                  isLocating: _isLocating,
                  onTap: _isSubmitting ? () {} : _useCurrentLocation,
                ),
                const SizedBox(height: WanderlySpacing.xxxl),

                WanderlyButton(
                  label: _isEditing ? 'Save Changes' : 'Add Place',
                  isLoading: _isSubmitting,
                  onPressed: _submit,
                ),
                const SizedBox(height: WanderlySpacing.lg),
              ],
            ),
          ),

          if (_isSubmitting)
            ModalBarrier(color: cs.scrim.withAlpha(102), dismissible: false),
          if (_isSubmitting)
            const Center(child: CircularProgressIndicator()),
        ],
      ),
    );
  }
}

class _ImagePickerTile extends StatelessWidget {
  const _ImagePickerTile({
    required this.image,
    required this.onTap,
    this.imageUrl,
  });

  final XFile? image;
  final String? imageUrl;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 180,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: cs.surfaceContainerHigh,
          borderRadius: WanderlyRadius.large,
        ),
        child: image != null
            ? Image.file(
                File(image!.path),
                fit: BoxFit.cover,
                width: double.infinity,
              )
            : (imageUrl != null && imageUrl!.isNotEmpty)
                ? Image.network(
                    imageUrl!,
                    fit: BoxFit.cover,
                    width: double.infinity,
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add_photo_alternate_rounded,
                        size: 40,
                        color: cs.onSurfaceVariant,
                      ),
                      const SizedBox(height: WanderlySpacing.sm),
                      Text(
                        'Add Photo (optional)',
                        style:
                            tt.labelLarge?.copyWith(color: cs.onSurfaceVariant),
                      ),
                    ],
                  ),
      ),
    );
  }
}

class _RatingRow extends StatelessWidget {
  const _RatingRow({required this.rating, required this.onChanged});

  final double rating;
  final ValueChanged<double>? onChanged;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.star_rounded, color: cs.primary, size: 20),
            const SizedBox(width: WanderlySpacing.sm),
            Text('Rating', style: tt.titleSmall),
            const Spacer(),
            Text(
              rating.toStringAsFixed(1),
              style: tt.titleSmall?.copyWith(
                color: cs.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        Slider(
          value: rating,
          min: 1.0,
          max: 5.0,
          divisions: 8,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class _LocationTile extends StatelessWidget {
  const _LocationTile({
    required this.lat,
    required this.lng,
    required this.isLocating,
    required this.onTap,
  });

  final double? lat;
  final double? lng;
  final bool isLocating;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final hasLocation = lat != null && lng != null;

    return InkWell(
      onTap: isLocating ? null : onTap,
      borderRadius: WanderlyRadius.medium,
      child: Ink(
        decoration: BoxDecoration(
          color: hasLocation ? cs.primaryContainer : cs.surfaceContainerHigh,
          borderRadius: WanderlyRadius.medium,
        ),
        child: Padding(
          padding: const EdgeInsets.all(WanderlySpacing.lg),
          child: Row(
            children: [
              Icon(
                Icons.my_location_rounded,
                color:
                    hasLocation ? cs.onPrimaryContainer : cs.onSurfaceVariant,
              ),
              const SizedBox(width: WanderlySpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hasLocation ? 'Location Set' : 'Use Current Location',
                      style: tt.titleSmall?.copyWith(
                        color: hasLocation
                            ? cs.onPrimaryContainer
                            : cs.onSurface,
                      ),
                    ),
                    if (hasLocation)
                      Text(
                        '${lat!.toStringAsFixed(5)}, ${lng!.toStringAsFixed(5)}',
                        style: tt.bodySmall?.copyWith(
                          color: cs.onPrimaryContainer.withAlpha(180),
                        ),
                      ),
                  ],
                ),
              ),
              if (isLocating)
                SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: cs.primary,
                  ),
                )
              else
                Icon(
                  hasLocation
                      ? Icons.check_circle_rounded
                      : Icons.chevron_right_rounded,
                  color: hasLocation
                      ? cs.onPrimaryContainer
                      : cs.onSurfaceVariant,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
