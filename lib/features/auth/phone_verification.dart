import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../core/services/auth_service.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/ev_components.dart';
import 'phone_auth_frame.dart';

Future<PhoneAuthCredential?> requestPhoneCredential(
  BuildContext context,
  AuthService auth,
  String phone, {
  Future<void> Function(PhoneAuthCredential)? verify,
}) => Navigator.of(context).push<PhoneAuthCredential>(
  MaterialPageRoute(
    builder: (_) =>
        PhoneVerificationScreen(auth: auth, phone: phone, verify: verify),
  ),
);

class PhoneVerificationScreen extends StatefulWidget {
  const PhoneVerificationScreen({
    super.key,
    required this.auth,
    required this.phone,
    this.verify,
  });
  final AuthService auth;
  final String phone;
  final Future<void> Function(PhoneAuthCredential)? verify;
  @override
  State<PhoneVerificationScreen> createState() =>
      _PhoneVerificationScreenState();
}

class _PhoneVerificationScreenState extends State<PhoneVerificationScreen> {
  final _code = TextEditingController();
  final _focus = FocusNode();
  Timer? _timer;
  String? _verificationId;
  int? _resendToken;
  String? _error;
  int _seconds = 0;
  bool _sending = true;
  bool _finished = false;
  bool _verifying = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_focusChanged);
    _send();
  }

  void _focusChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _finish(PhoneAuthCredential credential) async {
    if (!mounted || _finished || _verifying) return;
    setState(() {
      _verifying = true;
      _error = null;
    });
    try {
      await widget.verify?.call(credential);
      if (!mounted || _finished) return;
      _finished = true;
      Navigator.of(context).pop(credential);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _verifying = false;
        _error =
            error is FirebaseAuthException &&
                error.code == 'invalid-verification-code'
            ? 'Incorrect code. Please try again.'
            : 'Verification failed. Please try again.';
      });
    }
  }

  void _startCountdown() {
    _timer?.cancel();
    _seconds = 30;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() => _seconds--);
      if (_seconds <= 0) timer.cancel();
    });
  }

  Future<void> _send() async {
    if (_finished) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await widget.auth.verifyPhone(
        phone: widget.phone,
        resendToken: _resendToken,
        onVerified: _finish,
        onError: (error) {
          if (!mounted || _finished) return;
          setState(() {
            _sending = false;
            _error = 'Unable to send SMS (${error.code}). Try again.';
          });
        },
        onCodeSent: (id, token) {
          if (!mounted || _finished) return;
          setState(() {
            _verificationId = id;
            _resendToken = token;
            _sending = false;
            _code.clear();
            _startCountdown();
          });
        },
        onTimeout: (id) {
          if (mounted && !_finished) setState(() => _verificationId = id);
        },
      );
    } catch (_) {
      if (!mounted || _finished) return;
      setState(() {
        _sending = false;
        _error = 'Unable to send SMS. Try again.';
      });
    }
  }

  void _submit() {
    if (_verificationId == null || _code.text.length != 6) {
      setState(() => _error = 'Enter the 6-digit SMS code.');
      return;
    }
    _finish(widget.auth.credential(_verificationId!, _code.text));
  }

  @override
  void dispose() {
    _finished = true;
    _timer?.cancel();
    _focus.removeListener(_focusChanged);
    _focus.dispose();
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_verifying,
    child: PhoneAuthFrame(
      title: 'Verify Your Number',
      subtitle: 'Enter the 6-digit OTP sent to your mobile number to continue.',
      footer: "Didn't receive the code? Check your SMS inbox.",
      onBack: () {
        if (!_verifying) Navigator.of(context).pop();
      },
      child: EvCard(
        backgroundColor: Colors.white.withValues(alpha: 0.97),
        radius: EvRadii.xl,
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: EvColors.primaryContainer.withValues(alpha: 0.72),
                borderRadius: BorderRadius.circular(EvRadii.md),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.verified_user,
                    color: EvColors.primary,
                    size: 19,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _sending
                          ? 'Sending OTP…'
                          : _verificationId == null
                          ? widget.phone
                          : 'OTP sent to ${widget.phone}',
                      style: EvTextStyles.bodyMd.copyWith(
                        color: EvColors.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  TextButton(
                    onPressed: _verifying
                        ? null
                        : () => Navigator.of(context).pop(),
                    child: const Text('Change'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Enter 6-digit OTP',
                    style: EvTextStyles.labelLg.copyWith(
                      color: const Color(0xff17372a),
                    ),
                  ),
                ),
                if (_sending)
                  const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                else if (_seconds > 0)
                  Text(
                    'Resend in ${_seconds}s',
                    style: EvTextStyles.labelSm.copyWith(
                      color: EvColors.primary,
                    ),
                  )
                else
                  TextButton(onPressed: _send, child: const Text('Resend OTP')),
              ],
            ),
            const SizedBox(height: 8),
            LayoutBuilder(
              builder: (context, constraints) {
                const digitCount = 6;
                const gap = 8.0;
                final boxWidth =
                    (constraints.maxWidth - gap * (digitCount - 1)) /
                    digitCount;
                final activeIndex = _code.text.length.clamp(0, digitCount - 1);

                return SizedBox(
                  height: 64,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _focus.requestFocus,
                    child: Stack(
                      children: [
                        Row(
                          children: [
                            for (var i = 0; i < digitCount; i++) ...[
                              if (i > 0) const SizedBox(width: gap),
                              SizedBox(
                                width: boxWidth,
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 160),
                                  curve: Curves.easeOut,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: i < _code.text.length
                                        ? EvColors.primaryContainer
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(
                                      EvRadii.md,
                                    ),
                                    border: Border.all(
                                      color: _focus.hasFocus && i == activeIndex
                                          ? EvColors.primary
                                          : EvColors.outline,
                                      width: _focus.hasFocus && i == activeIndex
                                          ? 2
                                          : 1.25,
                                    ),
                                    boxShadow:
                                        _focus.hasFocus && i == activeIndex
                                        ? [
                                            BoxShadow(
                                              color: EvColors.primary
                                                  .withValues(alpha: 0.12),
                                              blurRadius: 10,
                                              offset: const Offset(0, 3),
                                            ),
                                          ]
                                        : null,
                                  ),
                                  child: ExcludeSemantics(
                                    child: Text(
                                      i < _code.text.length
                                          ? _code.text[i]
                                          : '',
                                      textAlign: TextAlign.center,
                                      style: EvTextStyles.headlineMd.copyWith(
                                        color: EvColors.onPrimaryContainer,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        Positioned(
                          top: 0,
                          left: 0,
                          child: SizedBox(
                            width: 48,
                            height: 48,
                            child: Opacity(
                              // Keep one native input for SMS autofill and keyboard,
                              // but hide its decoration so it cannot draw over cells.
                              opacity: 0,
                              child: TextField(
                                controller: _code,
                                focusNode: _focus,
                                keyboardType: TextInputType.number,
                                textInputAction: TextInputAction.done,
                                autofillHints: const [
                                  AutofillHints.oneTimeCode,
                                ],
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  LengthLimitingTextInputFormatter(digitCount),
                                ],
                                enableInteractiveSelection: false,
                                autocorrect: false,
                                enableSuggestions: false,
                                decoration: const InputDecoration(
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  disabledBorder: InputBorder.none,
                                  errorBorder: InputBorder.none,
                                  focusedErrorBorder: InputBorder.none,
                                  filled: false,
                                  isCollapsed: true,
                                  contentPadding: EdgeInsets.zero,
                                ),
                                onChanged: (_) => setState(() => _error = null),
                                onSubmitted: (_) => _submit(),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: EvColors.error.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(EvRadii.md),
                    border: Border.all(
                      color: EvColors.error.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: EvColors.error,
                        size: 19,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _error!,
                          style: EvTextStyles.bodySm.copyWith(
                            color: EvColors.error,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 16),
            EvPrimaryButton(
              label: _verifying ? 'Verifying code…' : 'Verify & Continue',
              trailingIcon: Icons.arrow_forward,
              onPressed:
                  _verifying ||
                      _verificationId == null ||
                      _code.text.length != 6
                  ? null
                  : _submit,
            ),
          ],
        ),
      ),
    ),
  );
}
