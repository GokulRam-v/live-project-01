import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../core/services/local_profile_store.dart';
import '../../providers/firebase_providers.dart';
import '../../state/app_state.dart';
import '../../widgets/ev_components.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key, required this.state});
  final EvAppState state;

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  late final _name = TextEditingController(text: widget.state.userName);
  Uint8List? _photo;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _photoPicker() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final image = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 80,
      );
      if (image == null) return;
      final bytes = await image.readAsBytes();
      if (bytes.length > 5 * 1024 * 1024) {
        throw const FormatException('Photo is too large.');
      }
      if (mounted) setState(() => _photo = bytes);
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'Unable to read photo. Choose a smaller image.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty || name.length > 120) {
      setState(() => _error = 'Enter a name between 1 and 120 characters.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final user = ref.read(authServiceProvider).auth.currentUser;
      if (user == null) throw StateError('Not signed in');
      final existing = await LocalProfileStore.instance.read(user.uid);
      final photo = _photo ?? existing?.photo;
      await LocalProfileStore.instance.save(user.uid, name, photo);
      if (!mounted ||
          ref.read(authServiceProvider).auth.currentUser?.uid != user.uid) {
        return;
      }
      widget.state.setIdentity(
        verified: true,
        name: name,
        email: user.email ?? '',
        phone: user.phoneNumber ?? '',
        photoUrl: localPhotoUrl(photo),
      );
      Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Unable to save profile on this device.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: EvColors.surface,
    body: EvMobileFrame(
      child: Column(
        children: [
          EvHeader(
            title: 'Edit profile',
            subtitle: 'Update your personal details',
            onBack: _busy ? null : () => Navigator.of(context).pop(),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 22,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xff0c3c28), Color(0xff0b241a)],
                    ),
                    borderRadius: BorderRadius.circular(EvRadii.xl),
                  ),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 48,
                        backgroundColor: EvColors.primaryContainer,
                        foregroundImage: _photo != null
                            ? MemoryImage(_photo!)
                            : profileImage(widget.state.photoUrl),
                        child: const Icon(
                          Icons.person,
                          size: 44,
                          color: EvColors.primary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: _busy ? null : _photoPicker,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: BorderSide(
                            color: Colors.white.withValues(alpha: 0.35),
                          ),
                        ),
                        icon: const Icon(Icons.photo_library_outlined, size: 18),
                        label: const Text('Choose profile photo'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                Text('Personal information', style: EvTextStyles.titleMd),
                const SizedBox(height: 10),
                EvCard(
                  child: TextField(
                    controller: _name,
                    enabled: !_busy,
                    maxLength: 120,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Full name',
                      hintText: 'Enter your name',
                      prefixIcon: Icon(Icons.person_outline),
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                EvCard(
                  child: Row(
                    children: [
                      const Icon(Icons.phone_outlined, color: EvColors.primary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Verified mobile number', style: EvTextStyles.bodySm),
                            const SizedBox(height: 2),
                            Text(
                              widget.state.phoneNumber.isEmpty
                                  ? 'Not available'
                                  : widget.state.phoneNumber,
                              style: EvTextStyles.titleMd,
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.verified_outlined,
                        color: EvColors.primary,
                      ),
                    ],
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: EvColors.error.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(EvRadii.md),
                    ),
                    child: Text(
                      _error!,
                      style: EvTextStyles.bodySm.copyWith(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          EvStickyFooter(
            child: EvPrimaryButton(
              label: _busy ? 'Saving profile…' : 'Save changes',
              onPressed: _busy ? null : _save,
            ),
          ),
        ],
      ),
    ),
  );
}
