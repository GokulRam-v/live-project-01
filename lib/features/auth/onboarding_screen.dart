import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../routes.dart';
import '../../widgets/ev_components.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  Timer? _autoAdvanceTimer;
  int _index = 0;
  static const _slides = [
    (
      image: 'assets/images/find_charger_onboarding.jpg',
      title: 'Find your next charger',
      description: 'Explore charging stations on the map and discover their reported connector details.',
      icon: Icons.ev_station,
    ),
    (
      image: 'assets/images/plan_stops_onboarding.jpg',
      title: 'Plan every stop',
      description: 'Estimate range, charging stops and travel costs for your selected EV.',
      icon: Icons.route,
    ),
    (
      image: 'assets/images/navigate_onboarding.jpg',
      title: 'Navigate with confidence',
      description: 'Compare station details and open directions when you are ready to drive.',
      icon: Icons.navigation_outlined,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _autoAdvanceTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      if (!_controller.hasClients || !mounted) return;
      final nextPage = (_index + 1) % _slides.length;
      _controller.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 550),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _autoAdvanceTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _getStarted() {
    _autoAdvanceTimer?.cancel();
    context.go(EvRoutes.login);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xff071b15),
    body: Stack(
      fit: StackFit.expand,
      children: [
        PageView.builder(
          controller: _controller,
          itemCount: _slides.length,
          onPageChanged: (index) => setState(() => _index = index),
          itemBuilder: (context, index) {
            final slide = _slides[index];
            return Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  slide.image,
                  cacheWidth: 1080,
                  fit: BoxFit.cover,
                  alignment: Alignment.center,
                  excludeFromSemantics: true,
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.58),
                        Colors.transparent,
                        const Color(0xff071b15).withValues(alpha: 0.90),
                        const Color(0xff071b15),
                      ],
                      stops: const [0, 0.34, 0.76, 1],
                    ),
                  ),
                ),
                SafeArea(
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 80, 24, 152),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 480),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xff153d2b),
                                border: Border.all(
                                  color: const Color(0xff38784e),
                                ),
                                borderRadius: BorderRadius.circular(24),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    slide.icon,
                                    color: const Color(0xff83f5af),
                                    size: 17,
                                  ),
                                  const SizedBox(width: 7),
                                  Text(
                                    const [
                                      'CHARGER MAP',
                                      'TRIP PLANNING',
                                      'DIRECTIONS',
                                    ][index],
                                    style: const TextStyle(
                                      color: Color(0xffa3f6bd),
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1.2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              slide.title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 34,
                                height: 1.08,
                                letterSpacing: -0.9,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              slide.description,
                              style: const TextStyle(
                                color: Color(0xffe0eee5),
                                fontSize: 16,
                                height: 1.45,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
        SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  const EvBrandMark(size: 36),
                  const SizedBox(width: 10),
                  const Text(
                    'EV Charger',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      shadows: [Shadow(color: Colors.black54, blurRadius: 8)],
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xff102a20).withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white24),
                    ),
                    child: Text(
                      '0${_index + 1} / 0${_slides.length}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        SafeArea(
          child: Align(
            alignment: Alignment.bottomCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 0; i < _slides.length; i++)
                          Semantics(
                            button: true,
                            label: 'Go to page ${i + 1}',
                            child: GestureDetector(
                              onTap: () => _controller.animateToPage(
                                i,
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeOutCubic,
                              ),
                              child: SizedBox(
                                width: 48,
                                height: 36,
                                child: Center(
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 220),
                                    width: i == _index ? 36 : 16,
                                    height: 4,
                                    decoration: BoxDecoration(
                                      color: i == _index
                                          ? const Color(0xff83f5af)
                                          : Colors.white54,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xff83f5af),
                          foregroundColor: const Color(0xff092719),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        onPressed: _getStarted,
                        icon: const Icon(Icons.arrow_forward, size: 20),
                        label: const Text(
                          'Get Started',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => context.push(EvRoutes.privacyPolicy),
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white70,
                      ),
                      child: const Text('Privacy Policy'),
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
