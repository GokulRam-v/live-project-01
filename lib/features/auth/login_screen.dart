import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../providers/firebase_providers.dart';
import '../../routes.dart';
import '../../widgets/ev_components.dart';
import 'phone_verification.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});
  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _phone = TextEditingController();
  final _country = TextEditingController(text: '+91');
  String? _error;
  bool _busy = false;

  InputDecoration _fieldDecoration({String? hint, bool centered = false}) =>
      InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Color(0xff52645a)),
        filled: true,
        fillColor: const Color(0xfffdfefd),
        contentPadding: EdgeInsets.symmetric(
          horizontal: centered ? 8 : 12,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(EvRadii.md),
          borderSide: const BorderSide(color: EvColors.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(EvRadii.md),
          borderSide: const BorderSide(color: EvColors.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(EvRadii.md),
          borderSide: const BorderSide(color: EvColors.primary, width: 2),
        ),
      );

  @override
  void dispose() {
    _phone.dispose();
    _country.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final prefix = _country.text.trim();
    final phone = _phone.text.replaceAll(RegExp(r'[\s()-]'), '');
    final full = '$prefix$phone';
    if (!RegExp(r'^\+[1-9]\d{0,2}$').hasMatch(prefix) ||
        !RegExp(r'^\+[1-9]\d{7,14}$').hasMatch(full) ||
        (prefix == '+91' && phone.length != 10)) {
      setState(() => _error = 'Enter a valid mobile number and country code.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      bool? isNew;
      final credential = await requestPhoneCredential(
        context,
        ref.read(authServiceProvider),
        full,
        verify: (credential) async {
          isNew = await ref.read(authRepositoryProvider).signIn(credential);
        },
      );
      if (credential == null || !mounted) return;
      final appState = ref.read(appStateProvider);
      await appState.initialize(
        userId: FirebaseAuth.instance.currentUser?.uid ?? '__guest__',
      );
      if (!mounted) return;
      final telemetry = ref.read(telemetryProvider);
      unawaited(
        (isNew == true ? telemetry.register('phone') : telemetry.login('phone'))
            .catchError((Object _) {}),
      );
      context.go(
        appState.hasVehicle ? EvRoutes.homeShell : EvRoutes.vehicleSetup,
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              error is FirebaseAuthException
                  ? 'Verification failed (${error.code}). Please try again.'
                  : 'Unable to sign in. Please try again.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _back() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      context.go(EvRoutes.onboarding);
    }
  }

  @override
  Widget build(BuildContext context) {
    final heroHeight = (MediaQuery.sizeOf(context).height * 0.40).clamp(
      200.0,
      340.0,
    );
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xfff5f7f6),
        body: SafeArea(
          top: false,
          bottom: false,
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: heroHeight,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.asset(
                            'assets/images/login_ev.jpg',
                            fit: BoxFit.cover,
                            alignment: const Alignment(0, 0.65),
                            excludeFromSemantics: true,
                          ),
                          DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.black.withValues(alpha: 0.72),
                                  Colors.black.withValues(alpha: 0.12),
                                  Colors.black.withValues(alpha: 0.48),
                                ],
                                stops: const [0, 0.5, 1],
                              ),
                            ),
                          ),
                          Positioned(
                            top: MediaQuery.paddingOf(context).top + 10,
                            left: 16,
                            right: 20,
                            child: Row(
                              children: [
                                IconButton(
                                  tooltip: 'Back',
                                  onPressed: _back,
                                  style: IconButton.styleFrom(
                                    backgroundColor: const Color(0xff17352f),
                                    foregroundColor: Colors.white,
                                  ),
                                  icon: const Icon(Icons.arrow_back),
                                ),
                                const Spacer(),
                                const EvBrandMark(size: 32),
                                const SizedBox(width: 8),
                                const Text(
                                  'EV Charger',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Positioned(
                            bottom: 16,
                            left: 20,
                            right: 20,
                            child: Text(
                              'Your EV companion',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                shadows: [
                                  Shadow(color: Colors.black54, blurRadius: 6),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: 1),
                      duration: MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : const Duration(milliseconds: 320),
                      curve: Curves.easeOutCubic,
                      builder: (context, value, child) => Opacity(
                        opacity: value,
                        child: Transform.translate(
                          offset: Offset(0, 10 * (1 - value)),
                          child: child,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(22, 24, 22, 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text(
                              'Sign in or create account',
                              style: TextStyle(
                                color: Color(0xff10251d),
                                fontSize: 26,
                                height: 1.2,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Verify your mobile number to access your EV profile.',
                              style: TextStyle(
                                color: Color(0xff42554c),
                                fontSize: 15,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 24),
                            const Text(
                              'Mobile number',
                              style: TextStyle(
                                color: Color(0xff18372b),
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                  width: 76,
                                  child: TextField(
                                    controller: _country,
                                    keyboardType: TextInputType.phone,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: Color(0xff10251d),
                                    ),
                                    decoration: _fieldDecoration(
                                      centered: true,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: TextField(
                                    controller: _phone,
                                    keyboardType: TextInputType.phone,
                                    style: const TextStyle(
                                      color: Color(0xff10251d),
                                      fontSize: 16,
                                    ),
                                    autofillHints: const [
                                      AutofillHints.telephoneNumberNational,
                                    ],
                                    inputFormatters: [
                                      FilteringTextInputFormatter.allow(
                                        RegExp(r'[\d\s()-]'),
                                      ),
                                    ],
                                    decoration: _fieldDecoration(
                                      hint: 'Mobile number',
                                    ),
                                    onSubmitted: (_) {
                                      if (!_busy) _login();
                                    },
                                  ),
                                ),
                              ],
                            ),
                            if (_error != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  _error!,
                                  style: const TextStyle(
                                    color: Color(0xffa32020),
                                  ),
                                ),
                              ),
                            const SizedBox(height: 18),
                            EvPrimaryButton(
                              label: _busy ? 'Verifying...' : 'Get OTP',
                              trailingIcon: Icons.sms_outlined,
                              onPressed: _busy ? null : _login,
                            ),
                            const SizedBox(height: 14),
                            TextButton.icon(
                              onPressed: _busy
                                  ? null
                                  : () => context.go(EvRoutes.homeShell),
                              icon: const Icon(Icons.explore_outlined),
                              label: const Text('Browse stations as guest'),
                            ),
                            TextButton(
                              onPressed: () =>
                                  context.push(EvRoutes.privacyPolicy),
                              child: const Text('Privacy Policy'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
