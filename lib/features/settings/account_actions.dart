import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/firebase_providers.dart';
import '../../routes.dart';
import '../auth/phone_verification.dart';

Future<void> signOutAccount(BuildContext context, WidgetRef ref) async {
  final auth = ref.read(authServiceProvider);
  try {
    await ref.read(messagingProvider).detachUser();
  } catch (_) {
    // Sign out even when the device record cannot be removed offline.
  }
  try {
    await auth.signOut();
    unawaited(ref.read(telemetryProvider).logout().catchError((Object _) {}));
    if (context.mounted) context.go(EvRoutes.login);
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to sign out. Please try again.')),
      );
    }
  }
}

Future<void> deleteAccount(BuildContext context, WidgetRef ref) async {
  final user = ref.read(authServiceProvider).auth.currentUser;
  if (user == null) return;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Delete account?'),
      content: const Text(
        'Your account and profile data will be permanently deleted. You will verify your phone number again.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;
  try {
    final phone = user.phoneNumber;
    if (phone == null) throw StateError('Phone number unavailable');
    final credential = await requestPhoneCredential(
      context,
      ref.read(authServiceProvider),
      phone,
    );
    if (credential == null || !context.mounted) return;
    await ref.read(authRepositoryProvider).deleteAccount(credential);
    if (context.mounted) context.go(EvRoutes.login);
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Unable to delete account. Verify your phone and try again.',
          ),
        ),
      );
    }
  }
}
