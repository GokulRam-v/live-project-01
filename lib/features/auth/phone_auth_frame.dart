import 'package:material_ui/material_ui.dart';

import '../../widgets/ev_components.dart';

class PhoneAuthFrame extends StatelessWidget {
  const PhoneAuthFrame({
    super.key,
    required this.title,
    required this.subtitle,
    required this.footer,
    required this.child,
    required this.onBack,
  });

  final String title, subtitle, footer;
  final Widget child;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xffedf5f1),
    body: Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          'assets/images/otp_background.jpg',
          fit: BoxFit.cover,
          excludeFromSemantics: true,
        ),
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xd9f5faf7),
                  Color(0xcff4f8f6),
                  Color(0xe6f5faf7),
                ],
              ),
            ),
          ),
        ),
        SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          tooltip: 'Back',
                          onPressed: onBack,
                          style: IconButton.styleFrom(
                            backgroundColor: const Color(0xff103c2a),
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
                            color: Color(0xff102d20),
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            shadows: [
                              Shadow(color: Colors.white70, blurRadius: 8),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Expanded(
                      child: SingleChildScrollView(
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              title,
                              style: const TextStyle(
                                color: Color(0xff10251d),
                                fontSize: 27,
                                height: 1.2,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              subtitle,
                              style: const TextStyle(
                                color: Color(0xff394f44),
                                fontSize: 16,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 20),
                            TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0, end: 1),
                              duration: MediaQuery.disableAnimationsOf(context)
                                  ? Duration.zero
                                  : const Duration(milliseconds: 300),
                              curve: Curves.easeOutCubic,
                              child: child,
                              builder: (context, value, child) => Opacity(
                                opacity: value,
                                child: Transform.translate(
                                  offset: Offset(0, 10 * (1 - value)),
                                  child: child,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (MediaQuery.viewInsetsOf(context).bottom == 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.92),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          footer,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Color(0xff34483d),
                            fontSize: 13,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
