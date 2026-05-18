import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import 'package:wanderly/core/theme/stitch_theme.dart';
import 'package:wanderly/features/profile/presentation/providers/user_provider.dart';
import 'package:wanderly/shared/widgets/wanderly_button.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _nameController = TextEditingController();
  String? _photoUrl;
  File? _localPhoto;
  List<String> _selectedCategories = [];
  List<String> _selectedBudgets = [];
  bool _isUploading = false;

  final _categories = [
    'Outdoor',
    'Parks',
    'Historic',
    'Museums',
    'Food',
    'Cafes',
    'Restaurants',
    'Shopping',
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = ref.read(currentUserProvider).valueOrNull;
      if (user != null) {
        _nameController.text = user.displayName ?? '';
        _photoUrl = user.photoUrl;
        _selectedCategories = List.from(user.preferredCategories);
        _selectedBudgets = user.budgetRange
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (image != null) {
      setState(() => _localPhoto = File(image.path));
    }
  }

  Future<String?> _uploadImage(String uid) async {
    if (_localPhoto == null) return _photoUrl;

    setState(() => _isUploading = true);
    try {
      final bytes = await _localPhoto!.readAsBytes();
      final fileExt = _localPhoto!.path.split('.').last;
      final fileName = '${const Uuid().v4()}.$fileExt';
      final filePath = 'avatars/$uid/$fileName';

      await Supabase.instance.client.storage
          .from('place-images')
          .uploadBinary(filePath, bytes);

      final url = Supabase.instance.client.storage
          .from('place-images')
          .getPublicUrl(filePath);

      return url;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Upload failed: $e')),
        );
      }
      return _photoUrl;
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  Future<void> _save() async {
    final user = ref.read(currentUserProvider).valueOrNull;
    if (user == null) return;

    final finalPhotoUrl = await _uploadImage(user.uid);

    await ref.read(profileNotifierProvider.notifier).updateProfile(
          displayName: _nameController.text.trim(),
          photoUrl: finalPhotoUrl,
          preferredCategories: _selectedCategories,
          budgetRange: _selectedBudgets.join(', '),
        );

    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(WanderlySpacing.xxl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Complete your profile', style: tt.headlineMedium),
            const SizedBox(height: WanderlySpacing.xs),
            Text('Help us personalize your experience',
                style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant)),
            const SizedBox(height: WanderlySpacing.xxl),

            Center(
              child: Stack(
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: cs.outlineVariant.withAlpha(50), width: 2),
                    ),
                    child: ClipOval(
                      child: _localPhoto != null
                          ? Image.file(_localPhoto!, fit: BoxFit.cover)
                          : (_photoUrl != null && _photoUrl!.isNotEmpty
                              ? CachedNetworkImage(imageUrl: _photoUrl!, fit: BoxFit.cover)
                              : Icon(Icons.person, size: 50, color: cs.outlineVariant)),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: GestureDetector(
                      onTap: _pickImage,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: cs.primary,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.camera_alt_rounded, size: 20, color: cs.onPrimary),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: WanderlySpacing.xxxl),

            Text('Name', style: tt.titleSmall),
            const SizedBox(height: WanderlySpacing.sm),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                hintText: 'Your name',
              ),
            ),
            const SizedBox(height: WanderlySpacing.xxl),

            Text('What interests you?', style: tt.titleMedium),
            Text('Select your favorite categories (optional)',
                style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
            const SizedBox(height: WanderlySpacing.md),
            Wrap(
              spacing: WanderlySpacing.sm,
              runSpacing: WanderlySpacing.sm,
              children: _categories.map((cat) {
                final isSelected = _selectedCategories.contains(cat);
                return FilterChip(
                  label: Text(cat),
                  selected: isSelected,
                  onSelected: (val) {
                    setState(() {
                      if (val) {
                        _selectedCategories.add(cat);
                      } else {
                        _selectedCategories.remove(cat);
                      }
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: WanderlySpacing.xxl),

            Text('Preferred budget range', style: tt.titleMedium),
            Text('Select one or more (optional)',
                style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
            const SizedBox(height: WanderlySpacing.md),
            Row(
              children: _budgets.map((b) {
                final val = b['value']!;
                final isSelected = _selectedBudgets.contains(val);
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          if (isSelected) {
                            _selectedBudgets.remove(val);
                          } else {
                            _selectedBudgets.add(val);
                          }
                        });
                      },
                      borderRadius: WanderlyRadius.medium,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: WanderlySpacing.lg),
                        decoration: BoxDecoration(
                          color: isSelected ? cs.primary : cs.surfaceContainerLowest,
                          borderRadius: WanderlyRadius.medium,
                          border: Border.all(
                            color: isSelected ? cs.primary : cs.outlineVariant.withAlpha(50),
                          ),
                        ),
                        child: Column(
                          children: [
                            Text(val,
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
            const SizedBox(height: WanderlySpacing.huge),

            WanderlyButton(
              label: 'Continue',
              isLoading: _isUploading,
              width: double.infinity,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
