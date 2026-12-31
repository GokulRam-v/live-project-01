import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'edit_profile_screen.dart';
import '../../core/services/local_profile_store.dart';
import '../../routes.dart';
import '../../state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/ev_components.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _showEditPage(BuildContext context, EvAppState state) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => EditProfileScreen(state: state)),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appState = EvAppScope.of(context);
    final vehicle = appState.selectedVehicle;
    final hasVehicle = appState.hasVehicle;

    return Scaffold(
      backgroundColor: EvColors.surface,
      body: EvMobileFrame(
        child: Column(
          children: [
            EvHeader(
              title: 'Profile',
              subtitle: 'Your account and EV details',
              onBack: () => Navigator.of(context).pop(),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xff0c3c28), Color(0xff0b241a)],
                      ),
                      borderRadius: BorderRadius.circular(EvRadii.xl),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x200b3b25),
                          blurRadius: 18,
                          offset: Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: const Color(0xff83f5af),
                                  width: 2,
                                ),
                              ),
                              child: CircleAvatar(
                                radius: 42,
                                backgroundColor: EvColors.primaryContainer,
                                foregroundImage: profileImage(
                                  appState.photoUrl,
                                ),
                                child: const Icon(
                                  Icons.person,
                                  size: 42,
                                  color: EvColors.primary,
                                ),
                              ),
                            ),
                            Positioned(
                              right: -2,
                              bottom: -1,
                              child: Material(
                                color: const Color(0xff83f5af),
                                shape: const CircleBorder(),
                                child: InkWell(
                                  customBorder: const CircleBorder(),
                                  onTap: appState.isSignedIn
                                      ? () => _showEditPage(context, appState)
                                      : null,
                                  child: const Padding(
                                    padding: EdgeInsets.all(8),
                                    child: Icon(
                                      Icons.camera_alt_outlined,
                                      size: 16,
                                      color: Color(0xff07341f),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),
                        Text(
                          appState.userName.isEmpty
                              ? 'Complete your profile'
                              : appState.userName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: EvTextStyles.headlineMd.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            if (appState.phoneNumber.isNotEmpty)
                              Text(
                                appState.phoneNumber,
                                style: EvTextStyles.bodySm.copyWith(
                                  color: Colors.white.withValues(alpha: 0.84),
                                ),
                              ),
                            _ProfileStatusPill(
                              label: appState.isSignedIn ? 'Verified' : 'Guest',
                              icon: appState.isSignedIn
                                  ? Icons.verified_outlined
                                  : Icons.explore_outlined,
                            ),
                          ],
                        ),
                        const SizedBox(height: 17),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () => _showEditPage(context, appState),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: BorderSide(
                                color: Colors.white.withValues(alpha: 0.35),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(EvRadii.md),
                              ),
                            ),
                            icon: const Icon(Icons.manage_accounts_outlined),
                            label: const Text('Edit profile details'),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text('Personal details', style: EvTextStyles.titleMd),
                  const SizedBox(height: 10),
                  EvCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        _DetailRow(
                          icon: Icons.person_outline,
                          label: 'Full name',
                          value: appState.userName.isEmpty
                              ? 'Not added yet'
                              : appState.userName,
                        ),
                        const Divider(
                          height: 1,
                          indent: 56,
                          color: EvColors.outlineVariant,
                        ),
                        _DetailRow(
                          icon: Icons.phone_outlined,
                          label: 'Mobile number',
                          value: appState.phoneNumber.isEmpty
                              ? 'Not added yet'
                              : appState.phoneNumber,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Your vehicle',
                          style: EvTextStyles.titleMd,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  EvCard(
                    onTap: () => context.push(EvRoutes.vehicleSetup),
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: EvColors.primaryContainer,
                            borderRadius: BorderRadius.circular(EvRadii.md),
                          ),
                          child: Icon(
                            hasVehicle
                                ? vehicle.category.icon
                                : Icons.electric_car_outlined,
                            color: EvColors.primary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                hasVehicle
                                    ? vehicle.displayName
                                    : 'Add your electric vehicle',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: EvTextStyles.titleMd,
                              ),
                              const SizedBox(height: 3),
                              Text(
                                hasVehicle
                                    ? '${vehicle.batteryKwh} kWh battery · ${vehicle.rangeKm} km range'
                                    : 'Choose a model to personalize trip planning',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: EvTextStyles.bodySm,
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right,
                          color: EvColors.secondaryText,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileStatusPill extends StatelessWidget {
  const _ProfileStatusPill({required this.label, required this.icon});

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: const Color(0xff83f5af).withValues(alpha: 0.16),
      borderRadius: BorderRadius.circular(EvRadii.full),
      border: Border.all(
        color: const Color(0xff83f5af).withValues(alpha: 0.35),
      ),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: const Color(0xff83f5af)),
        const SizedBox(width: 5),
        Text(
          label,
          style: EvTextStyles.labelSm.copyWith(color: const Color(0xffb8ffd0)),
        ),
      ],
    ),
  );
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(16),
    child: Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: EvColors.primaryContainer,
            borderRadius: BorderRadius.circular(EvRadii.sm),
          ),
          child: Icon(icon, size: 19, color: EvColors.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: EvTextStyles.bodySm),
              const SizedBox(height: 2),
              Text(
                value,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: EvTextStyles.titleMd,
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
