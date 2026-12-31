import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/firebase/firebase_options.dart';
import '../providers/firebase_providers.dart';

import 'dart:async';

import '../models/ev_models.dart';
import '../core/theme/app_theme.dart';

/// Constrains mobile screens comfortably on desktop/tablet while staying full-width on phones.
class EvMobileFrame extends StatelessWidget {
  const EvMobileFrame({
    super.key,
    required this.child,
    this.backgroundColor = EvColors.surface,
  });

  final Widget child;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: EvColors.surfaceContainerLow,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: ColoredBox(color: backgroundColor, child: child),
        ),
      ),
    );
  }
}

class EvHeader extends StatelessWidget {
  const EvHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.onBack,
    this.trailing,
    this.backIcon = Icons.arrow_back,
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onBack;
  final Widget? trailing;
  final IconData backIcon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      decoration: const BoxDecoration(
        color: EvColors.surfaceContainer,
        border: Border(bottom: BorderSide(color: EvColors.outlineVariant)),
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            if (onBack != null) ...[
              EvCircleIconButton(
                icon: backIcon,
                onTap: onBack!,
                semanticLabel: 'Back',
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: EvTextStyles.headlineSm,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: EvTextStyles.bodySm,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}

class EvCircleIconButton extends StatelessWidget {
  const EvCircleIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.semanticLabel,
    this.backgroundColor = EvColors.surfaceContainerLow,
    this.iconColor = EvColors.onSurface,
    this.borderColor,
    this.size = 38,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String? semanticLabel;
  final Color backgroundColor;
  final Color iconColor;
  final Color? borderColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: Material(
        color: backgroundColor,
        shape: CircleBorder(
          side: borderColor != null
              ? BorderSide(color: borderColor!)
              : BorderSide.none,
        ),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: size,
            height: size,
            child: Icon(icon, size: 20, color: iconColor),
          ),
        ),
      ),
    );
  }
}

class EvPrimaryButton extends ConsumerWidget {
  const EvPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.trailingIcon,
    this.backgroundColor = EvColors.primary,
    this.foregroundColor = EvColors.onPrimary,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final IconData? trailingIcon;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _PressFeedback(
      enabled: onPressed != null,
      child: SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: onPressed == null
              ? null
              : () {
                  if (AppFirebaseOptions.configured) {
                    unawaited(
                      ref
                          .read(telemetryProvider)
                          .button(label)
                          .catchError((Object _) {}),
                    );
                  }
                  onPressed!();
                },
          style: FilledButton.styleFrom(
            backgroundColor: backgroundColor,
            foregroundColor: foregroundColor,
            disabledBackgroundColor: backgroundColor.withAlpha(115),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(EvRadii.md),
            ),
            elevation: 0,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 19),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  label,
                  style: EvTextStyles.labelLg.copyWith(color: foregroundColor),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (trailingIcon != null) ...[
                const SizedBox(width: 8),
                Icon(trailingIcon, size: 18),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PressFeedback extends StatefulWidget {
  const _PressFeedback({required this.enabled, required this.child});
  final bool enabled;
  final Widget child;
  @override
  State<_PressFeedback> createState() => _PressFeedbackState();
}

class _PressFeedbackState extends State<_PressFeedback> {
  bool _pressed = false;
  void _release() {
    if (_pressed && mounted) setState(() => _pressed = false);
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: widget.enabled
        ? (_) => setState(() => _pressed = true)
        : null,
    onPointerUp: (_) => _release(),
    onPointerCancel: (_) => _release(),
    child: AnimatedScale(
      scale:
          _pressed && widget.enabled && !MediaQuery.disableAnimationsOf(context)
          ? 0.98
          : 1,
      duration: const Duration(milliseconds: 120),
      child: widget.child,
    ),
  );
}

class EvSecondaryButton extends ConsumerWidget {
  const EvSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.backgroundColor = EvColors.primaryContainer,
    this.foregroundColor = EvColors.onPrimaryContainer,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: onPressed == null
            ? null
            : () {
                if (AppFirebaseOptions.configured) {
                  unawaited(
                    ref
                        .read(telemetryProvider)
                        .button(label)
                        .catchError((Object _) {}),
                  );
                }
                onPressed!();
              },
        style: FilledButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: foregroundColor,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(EvRadii.md),
          ),
          elevation: 0,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 18),
              const SizedBox(width: 6),
            ],
            Flexible(
              child: Text(
                label,
                style: EvTextStyles.labelLg.copyWith(color: foregroundColor),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class EvCard extends StatelessWidget {
  const EvCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.selected = false,
    this.borderColor,
    this.backgroundColor = EvColors.surfaceContainer,
    this.radius = EvRadii.lg,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool selected;
  final Color? borderColor;
  final Color backgroundColor;
  final double radius;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final resolvedBorder =
        borderColor ?? (selected ? EvColors.primary : EvColors.outlineVariant);

    final content = AnimatedContainer(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: resolvedBorder, width: selected ? 2 : 1),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF173B28)
                .withValues(alpha: selected ? 0.10 : 0.045),
            blurRadius: selected ? 16 : 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );

    if (onTap == null) return content;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        child: content,
      ),
    );
  }
}

class EvStatusBadge extends StatelessWidget {
  const EvStatusBadge({
    super.key,
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  factory EvStatusBadge.station(StationStatus status) {
    switch (status) {
      case StationStatus.available:
        return const EvStatusBadge(
          label: 'Available',
          backgroundColor: EvColors.successContainer,
          foregroundColor: EvColors.onSuccessContainer,
        );
      case StationStatus.busy:
        return const EvStatusBadge(
          label: 'Busy',
          backgroundColor: EvColors.warningContainer,
          foregroundColor: EvColors.onWarningContainer,
        );
      case StationStatus.offline:
        return const EvStatusBadge(
          label: 'Offline',
          backgroundColor: EvColors.errorContainer,
          foregroundColor: EvColors.onErrorContainer,
        );
    }
  }

  final String label;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(EvRadii.full),
      ),
      child: Text(
        label,
        style: EvTextStyles.labelSm.copyWith(color: foregroundColor),
      ),
    );
  }
}

class EvStickyFooter extends StatelessWidget {
  const EvStickyFooter({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: const BoxDecoration(
        color: EvColors.surfaceContainer,
        border: Border(top: BorderSide(color: EvColors.outlineVariant)),
      ),
      child: SafeArea(top: false, child: child),
    );
  }
}

class EvBottomNavBar extends StatelessWidget {
  const EvBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.sessionActive = false,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final bool sessionActive;

  @override
  Widget build(BuildContext context) {
    final animationDuration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 220);
    final compact = MediaQuery.sizeOf(context).width < 360;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final items = [
      (
        icon: Icons.home_outlined,
        activeIcon: Icons.home,
        label: 'Home',
        badge: false,
      ),
      (
        icon: Icons.ev_station_outlined,
        activeIcon: Icons.ev_station,
        label: 'Stations',
        badge: false,
      ),
      (
        icon: Icons.route_outlined,
        activeIcon: Icons.route,
        label: 'Trips',
        badge: false,
      ),
      (
        icon: Icons.person_outline,
        activeIcon: Icons.person,
        label: 'More',
        badge: false,
      ),
      (
        icon: Icons.bolt_outlined,
        activeIcon: Icons.bolt,
        label: 'Live',
        badge: sessionActive,
      ),
    ];

    return Container(
      height: 76 + bottomInset,
      decoration: const BoxDecoration(
        color: EvColors.surfaceContainer,
        border: Border(top: BorderSide(color: EvColors.outlineVariant)),
      ),
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                compact ? 8 : 12,
                6,
                compact ? 8 : 12,
                6,
              ),
              child: Row(
                children: List.generate(items.length * 2 - 1, (position) {
                  if (position.isOdd) {
                    return Container(
                      width: 1,
                      height: 28,
                      margin: EdgeInsets.symmetric(horizontal: compact ? 1 : 3),
                      color: EvColors.outlineVariant.withValues(alpha: 0.7),
                    );
                  }
                  final i = position ~/ 2;
                  final selected = i == currentIndex;
                  final item = items[i];
                  final isLive = i == 4;
                  final liveActive = item.badge;
                  final color = selected
                      ? (isLive
                            ? EvColors.brandGreen
                            : EvColors.onPrimaryContainer)
                      : (liveActive
                            ? EvColors.brandGreen
                            : EvColors.secondaryText);
                  return Expanded(
                    child: Semantics(
                      button: true,
                      selected: selected,
                      label: '${item.label} tab',
                      child: Tooltip(
                        message: item.label,
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () => onTap(i),
                            borderRadius: BorderRadius.circular(EvRadii.lg),
                            child: Padding(
                              padding: const EdgeInsets.all(2),
                              child: AnimatedContainer(
                                duration: animationDuration,
                                curve: Curves.easeOutCubic,
                                constraints: BoxConstraints(
                                  minHeight: compact ? 50 : 56,
                                ),
                                padding: EdgeInsets.symmetric(
                                  horizontal: compact ? 2 : 5,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? (isLive
                                            ? EvColors.lightGreen
                                            : EvColors.primaryContainer)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(
                                    EvRadii.lg,
                                  ),
                                  border: selected
                                      ? Border.all(
                                          color:
                                              (isLive
                                                      ? EvColors.brandGreen
                                                      : EvColors.primary)
                                                  .withValues(alpha: 0.18),
                                        )
                                      : null,
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    AnimatedScale(
                                      scale: selected ? 1.08 : 1,
                                      duration: animationDuration,
                                      curve: Curves.easeOutBack,
                                      child: Stack(
                                        clipBehavior: Clip.none,
                                        children: [
                                          AnimatedSwitcher(
                                            duration: animationDuration,
                                            switchInCurve: Curves.easeOutBack,
                                            transitionBuilder:
                                                (child, animation) =>
                                                    FadeTransition(
                                                      opacity: animation,
                                                      child: ScaleTransition(
                                                        scale: animation,
                                                        child: child,
                                                      ),
                                                    ),
                                            child: Icon(
                                              selected
                                                  ? item.activeIcon
                                                  : item.icon,
                                              key: ValueKey(selected),
                                              size: compact ? 20 : 22,
                                              color: color,
                                            ),
                                          ),
                                          if (liveActive && !selected)
                                            Positioned(
                                              top: -2,
                                              right: -4,
                                              child: Container(
                                                width: 8,
                                                height: 8,
                                                decoration: const BoxDecoration(
                                                  color: EvColors.brandGreen,
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    AnimatedDefaultTextStyle(
                                      duration: animationDuration,
                                      curve: Curves.easeOutCubic,
                                      style: EvTextStyles.labelSm.copyWith(
                                        fontSize: compact ? 11 : 12,
                                        color: color,
                                        fontWeight: selected
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                      ),
                                      child: Text(
                                        item.label,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class EvBrandMark extends StatelessWidget {
  const EvBrandMark({super.key, this.size = 28});

  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: const _EvChargerLogoPainter(),
    );
  }
}

class _EvChargerLogoPainter extends CustomPainter {
  const _EvChargerLogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final height = size.height;
    final bounds = Offset.zero & size;
    canvas.drawRRect(
      RRect.fromRectAndRadius(bounds, Radius.circular(width * 0.15)),
      Paint()..color = const Color(0xff050b17),
    );

    final hexagon = Path()
      ..moveTo(width * 0.5, height * 0.10)
      ..lineTo(width * 0.86, height * 0.30)
      ..lineTo(width * 0.86, height * 0.70)
      ..lineTo(width * 0.5, height * 0.90)
      ..lineTo(width * 0.14, height * 0.70)
      ..lineTo(width * 0.14, height * 0.30)
      ..close();
    canvas.drawPath(
      hexagon,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width * 0.055
        ..strokeJoin = StrokeJoin.round
        ..color = const Color(0xff07565d),
    );
    canvas.drawPath(
      hexagon,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width * 0.027
        ..strokeJoin = StrokeJoin.round
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xff00d9ee), Color(0xff27edb4)],
        ).createShader(bounds),
    );

    final circuitPaint = Paint()
      ..color = const Color(0xff13d9d4)
      ..strokeWidth = width * 0.016
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(width * 0.02, height * 0.5),
      Offset(width * 0.14, height * 0.5),
      circuitPaint,
    );
    canvas.drawLine(
      Offset(width * 0.86, height * 0.5),
      Offset(width * 0.98, height * 0.5),
      circuitPaint..color = const Color(0xff35efb0),
    );
    canvas.drawCircle(
      Offset(width * 0.03, height * 0.5),
      width * 0.022,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width * 0.012
        ..color = const Color(0xff13d9d4),
    );
    canvas.drawCircle(
      Offset(width * 0.97, height * 0.5),
      width * 0.022,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width * 0.012
        ..color = const Color(0xff35efb0),
    );

    final bolt = Path()
      ..moveTo(width * 0.55, height * 0.25)
      ..lineTo(width * 0.36, height * 0.53)
      ..lineTo(width * 0.49, height * 0.53)
      ..lineTo(width * 0.44, height * 0.76)
      ..lineTo(width * 0.65, height * 0.45)
      ..lineTo(width * 0.52, height * 0.45)
      ..close();
    canvas.drawPath(
      bolt,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomRight,
          colors: [Color(0xff00d9ee), Color(0xff32efb4)],
        ).createShader(bounds),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
