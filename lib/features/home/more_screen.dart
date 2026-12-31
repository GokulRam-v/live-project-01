import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../routes.dart';
import '../../core/services/local_profile_store.dart';
import '../../state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/ev_components.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = EvAppScope.of(context);

    final menuItems = [
      (
        icon: Icons.account_balance_wallet_outlined,
        title: 'Wallet',
        subtitle: '₹${appState.walletBalance.toStringAsFixed(2)} available',
        route: EvRoutes.wallet,
      ),
      (
        icon: Icons.directions_car_outlined,
        title: 'Vehicle Management',
        subtitle: appState.hasVehicle
            ? appState.selectedVehicle.displayName
            : 'Add a vehicle to your garage',
        route: EvRoutes.vehicleSetup,
      ),
      (
        icon: Icons.settings_outlined,
        title: 'Settings',
        subtitle: 'Map, privacy and account options',
        route: EvRoutes.settings,
      ),
      (
        icon: Icons.help_outline,
        title: 'Help & Support',
        subtitle: '24/7 helpline, chat & FAQs',
        route: EvRoutes.helpSupport,
      ),
    ];

    final screenHeight = MediaQuery.sizeOf(context).height;
    final heroHeight = (screenHeight * 0.29).clamp(210.0, 285.0).toDouble();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: EvColors.surface,
        body: EvMobileFrame(
          child: Column(
            children: [
              SizedBox(
                height: heroHeight,
                width: double.infinity,
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(28),
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        'assets/images/more_hero.png',
                        fit: BoxFit.cover,
                        cacheWidth: 900,
                        alignment: Alignment.center,
                      ),
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Color(0x9901160e),
                              Color(0x44102018),
                              Color(0xe600120b),
                            ],
                          ),
                        ),
                      ),
                      SafeArea(
                        bottom: false,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 10, 20, 22),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const EvBrandMark(size: 34),
                                  const SizedBox(width: 9),
                                  const Text(
                                    'EV Charger',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const Spacer(),
                                  Container(
                                    padding: const EdgeInsets.all(9),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(
                                        alpha: 0.12,
                                      ),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white.withValues(
                                          alpha: 0.22,
                                        ),
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.bolt,
                                      color: Color(0xff83f5af),
                                      size: 19,
                                    ),
                                  ),
                                ],
                              ),
                              const Spacer(),
                              Text(
                                'More',
                                style: EvTextStyles.headlineLg.copyWith(
                                  color: Colors.white,
                                  fontSize: 36,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                'Manage your account and app settings',
                                style: EvTextStyles.bodyMd.copyWith(
                                  color: Colors.white.withValues(alpha: 0.86),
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
              Expanded(
                child: ListView(
                  // Keep the account card clear of the rounded hero edge on
                  // compact screens and when the system text scale is larger.
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
                  children: [
                    EvCard(
                      borderColor: EvColors.primary.withValues(alpha: 0.28),
                      onTap: () => context.push(EvRoutes.profile),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 28,
                            backgroundColor: EvColors.primaryContainer,
                            foregroundImage: profileImage(appState.photoUrl),
                            child: const Icon(
                              Icons.person,
                              color: EvColors.primary,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Your account',
                                  style: EvTextStyles.bodySm,
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  appState.userName.isEmpty
                                      ? 'Complete your profile'
                                      : appState.userName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: EvTextStyles.headlineSm,
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  appState.phoneNumber.isEmpty
                                      ? 'Manage your profile and account'
                                      : appState.phoneNumber,
                                  maxLines: 1,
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
                    const SizedBox(height: 14),
                    for (final item in menuItems)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: EvCard(
                          onTap: () => context.push(item.route),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 13,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: EvColors.primaryContainer,
                                  borderRadius: BorderRadius.circular(
                                    EvRadii.md,
                                  ),
                                ),
                                child: Icon(item.icon, color: EvColors.primary),
                              ),
                              const SizedBox(width: 13),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.title,
                                      style: EvTextStyles.titleMd,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      item.subtitle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: EvTextStyles.bodySm,
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.chevron_right,
                                size: 20,
                                color: EvColors.secondaryText,
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
