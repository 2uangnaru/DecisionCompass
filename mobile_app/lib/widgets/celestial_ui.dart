import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../app_locale.dart';
import '../l10n/app_localizations.dart';
import '../localized_presentation.dart';
import '../models.dart';
import '../theme.dart';

class CelestialScaffold extends StatelessWidget {
  const CelestialScaffold({
    super.key,
    required this.child,
    this.topColor = CompassColors.deep,
    this.bottomColor = const Color(0xFF18243C),
    this.safeArea = true,
  });

  final Widget child;
  final Color topColor;
  final Color bottomColor;
  final bool safeArea;

  @override
  Widget build(BuildContext context) {
    final content = Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [topColor, bottomColor],
            ),
          ),
        ),
        const IgnorePointer(child: CustomPaint(painter: _StarsPainter())),
        Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: child,
          ),
        ),
      ],
    );
    return Scaffold(body: safeArea ? SafeArea(child: content) : content);
  }
}

class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.selected = false,
    this.locked = false,
    this.onTap,
  });

  final Widget child;
  final EdgeInsets padding;
  final bool selected;
  final bool locked;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: onTap != null,
      selected: selected,
      child: Material(
        color: selected ? const Color(0xD11A2945) : CompassColors.glass,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(
            color: selected ? CompassColors.blueLight : CompassColors.line,
            width: selected ? 1.4 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          splashColor: locked ? Colors.transparent : null,
          highlightColor: locked ? Colors.transparent : null,
          hoverColor: locked ? Colors.transparent : null,
          splashFactory: locked ? NoSplash.splashFactory : null,
          borderRadius: BorderRadius.circular(22),
          child: AnimatedPadding(
            duration: const Duration(milliseconds: 180),
            padding: padding,
            child: child,
          ),
        ),
      ),
    );
  }
}

class ZodiacAvatar extends StatelessWidget {
  const ZodiacAvatar({
    super.key,
    this.size = 72,
    this.glow = false,
    this.isVip = false,
    this.sign = ZodiacSign.cancer,
  });

  final double size;
  final bool glow;
  final bool isVip;
  final ZodiacSign sign;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final crownSize = (size * 0.35).clamp(16.0, 32.0);

    final avatarBody = AnimatedSwitcher(
      duration: const Duration(milliseconds: 420),
      switchInCurve: Curves.easeOutBack,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.88, end: 1).animate(animation),
          child: child,
        ),
      ),
      child: Container(
        key: ValueKey(sign),
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: isVip
              ? Border.all(
                  color: const Color(0xFFF7D58C),
                  width: 1.5,
                )
              : null,
          boxShadow: isVip
              ? [
                  BoxShadow(
                    color: CompassColors.gold.withValues(alpha: 0.45),
                    blurRadius: size * 0.32,
                    spreadRadius: size * 0.04,
                  ),
                  BoxShadow(
                    color: const Color(0xFFD4AF37).withValues(alpha: 0.25),
                    blurRadius: size * 0.55,
                    spreadRadius: size * 0.02,
                  ),
                ]
              : (glow
                  ? [
                      BoxShadow(
                        color: CompassColors.blueLight.withValues(alpha: 0.3),
                        blurRadius: size * 0.38,
                        spreadRadius: size * 0.05,
                      ),
                    ]
                  : null),
        ),
        child: ClipOval(
          child: Image.asset(
            sign.assetPath,
            key: Key('zodiac_avatar_${sign.name}'),
            width: size,
            height: size,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
            gaplessPlayback: true,
            errorBuilder: (context, error, stackTrace) => DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF11192B),
                border: Border.all(
                  color: CompassColors.gold.withValues(alpha: 0.72),
                ),
              ),
              child: Center(
                child: Text(
                  sign.glyph,
                  style: TextStyle(
                    color: CompassColors.gold,
                    fontSize: size * 0.46,
                    height: 1,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    return Semantics(
      image: true,
      label: l10n.zodiacAvatarSemantics(zodiacLabel(l10n, sign)),
      child: isVip
          ? Stack(
              clipBehavior: Clip.none,
              children: [
                avatarBody,
                Positioned(
                  top: -crownSize * 0.52,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: IgnorePointer(
                      child: Text(
                        '👑',
                        style: TextStyle(
                          fontSize: crownSize,
                          height: 1.0,
                          shadows: [
                            Shadow(
                              color: Colors.black.withValues(alpha: 0.85),
                              blurRadius: 5,
                              offset: const Offset(0, 1.5),
                            ),
                            Shadow(
                              color: CompassColors.gold.withValues(alpha: 0.65),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            )
          : avatarBody,
    );
  }
}

class OrbitVisual extends StatefulWidget {
  const OrbitVisual({
    super.key,
    this.size = 250,
    this.labels = const [],
    this.sign,
    this.ringScale = 1.0,
    this.ringOpacity = 1.0,
    this.avatarScale = 1.0,
    this.avatarOpacity = 1.0,
  });

  final double size;
  final List<String> labels;
  final ZodiacSign? sign;
  final double ringScale;
  final double ringOpacity;
  final double avatarScale;
  final double avatarOpacity;

  @override
  State<OrbitVisual> createState() => _OrbitVisualState();
}

class _OrbitVisualState extends State<OrbitVisual>
    with SingleTickerProviderStateMixin {
  static const _orbitDuration = Duration(seconds: 14);

  final ValueNotifier<double> _progress = ValueNotifier(0);
  late final Ticker _ticker;

  @override
  void initState() {
    super.initState();
    // A 0..1 repeating controller jumps at each boundary because the rings
    // travel fractional turns per 14 seconds. Elapsed time never wraps, so
    // their angles and the orbit labels stay continuous at that boundary.
    _ticker = createTicker((elapsed) {
      _progress.value = elapsed.inMicroseconds / _orbitDuration.inMicroseconds;
    })..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final dimension = math.min(
      widget.size,
      math.max(180.0, MediaQuery.sizeOf(context).width - 48),
    );
    final theme = Theme.of(context);
    final textStyle = TextStyle(
      fontFamily:
          theme.textTheme.displayLarge?.fontFamily ??
          theme.textTheme.bodyMedium?.fontFamily ??
          CompassFonts.display,
      fontFamilyFallback:
          theme.textTheme.displayLarge?.fontFamilyFallback ??
          theme.textTheme.bodyMedium?.fontFamilyFallback ??
          CompassFonts.fallbackFor(AppLocale.english),
      color: CompassColors.secondary.withValues(alpha: 0.86),
      fontSize: dimension < 160 ? 6.5 : (dimension < 240 ? 7.5 : 8.0),
      letterSpacing: dimension < 160 ? 0.8 : (dimension < 240 ? 0.9 : 1.1),
      fontWeight: FontWeight.w600,
    );
    final centerChild = Center(
      child: widget.sign == null
          ? Icon(
              Icons.auto_awesome_rounded,
              size: dimension < 160 ? 32 : 48,
              color: CompassColors.gold,
            )
          : ZodiacAvatar(
              size: dimension < 160 ? 48 : 86,
              glow: true,
              sign: widget.sign!,
            ),
    );

    return SizedBox.square(
      dimension: dimension,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          Transform.scale(
            scale: widget.ringScale,
            child: Opacity(
              opacity: widget.ringOpacity.clamp(0.0, 1.0),
              child: AnimatedBuilder(
                animation: _progress,
                builder: (context, _) => CustomPaint(
                  size: Size.square(dimension),
                  painter: _OrbitPainter(
                    progress: reduceMotion ? 0.1 : _progress.value,
                    labels: widget.labels,
                    textStyle: textStyle,
                  ),
                ),
              ),
            ),
          ),
          Transform.scale(
            scale: widget.avatarScale,
            child: Opacity(
              opacity: widget.avatarOpacity.clamp(0.0, 1.0),
              child: centerChild,
            ),
          ),
        ],
      ),
    );
  }
}

class _OrbitPainter extends CustomPainter {
  const _OrbitPainter({
    required this.progress,
    required this.labels,
    this.textStyle,
  });

  final double progress;
  final List<String> labels;
  final TextStyle? textStyle;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = CompassColors.blueLight.withValues(alpha: 0.24);
    final glow = Paint()..color = CompassColors.blueLight;
    final radii = [
      size.width * 0.24,
      size.width * 0.32,
      size.width * 0.40,
      size.width * 0.49,
    ];

    for (var i = 0; i < radii.length; i++) {
      canvas.drawCircle(center, radii[i], line);
      final speeds = [1.0, -0.72, 0.85, -0.5];
      final angle = progress * math.pi * 2 * speeds[i] + i * 1.5;
      final dot = Offset(
        center.dx + math.cos(angle) * radii[i],
        center.dy + math.sin(angle) * radii[i],
      );
      final dotRadius = (i == 1 || i == 3) ? 3.2 : 2.2;
      canvas.drawCircle(dot, dotRadius, glow);
    }

    final effectiveTextStyle = (textStyle ?? const TextStyle()).copyWith(
      color:
          textStyle?.color ?? CompassColors.secondary.withValues(alpha: 0.86),
      fontSize: textStyle?.fontSize ?? 8,
      letterSpacing: textStyle?.letterSpacing ?? 1.1,
      fontWeight: textStyle?.fontWeight ?? FontWeight.w600,
      fontFamily: textStyle?.fontFamily ?? CompassFonts.display,
    );
    final count = labels.length;
    for (var i = 0; i < count; i++) {
      final angle = (i / count) * math.pi * 2 + progress * 0.35;
      final radius = size.width * (i.isEven ? 0.45 : 0.36);
      final offset = Offset(
        center.dx + math.cos(angle) * radius,
        center.dy + math.sin(angle) * radius,
      );
      final painter = TextPainter(
        text: TextSpan(text: labels[i], style: effectiveTextStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      painter.paint(canvas, offset - Offset(painter.width / 2, 5));
    }
  }

  @override
  bool shouldRepaint(covariant _OrbitPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.labels != labels ||
      oldDelegate.textStyle != textStyle;
}

class _StarsPainter extends CustomPainter {
  const _StarsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.22);
    for (var i = 0; i < 28; i++) {
      final x = ((i * 79) % 101) / 101 * size.width;
      final y = ((i * 47) % 97) / 97 * size.height;
      canvas.drawCircle(Offset(x, y), i % 5 == 0 ? 1.2 : 0.7, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// A gentle frosted celestial badge indicating an option requires watching an Ad to unlock.
class AdOptionBadge extends StatefulWidget {
  const AdOptionBadge({super.key, this.compact = false, this.trigger});

  final bool compact;
  final Listenable? trigger;

  @override
  State<AdOptionBadge> createState() => _AdOptionBadgeState();
}

class _AdOptionBadgeState extends State<AdOptionBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bounceController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
  );

  late final Animation<double> _scaleAnimation = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween(
        begin: 1.0,
        end: 1.30,
      ).chain(CurveTween(curve: Curves.easeOutBack)),
      weight: 45,
    ),
    TweenSequenceItem(
      tween: Tween(
        begin: 1.30,
        end: 1.0,
      ).chain(CurveTween(curve: Curves.easeInOut)),
      weight: 55,
    ),
  ]).animate(_bounceController);

  @override
  void initState() {
    super.initState();
    widget.trigger?.addListener(_onTrigger);
  }

  @override
  void didUpdateWidget(AdOptionBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.trigger != widget.trigger) {
      oldWidget.trigger?.removeListener(_onTrigger);
      widget.trigger?.addListener(_onTrigger);
    }
  }

  @override
  void dispose() {
    widget.trigger?.removeListener(_onTrigger);
    _bounceController.dispose();
    super.dispose();
  }

  void _onTrigger() {
    _bounceController.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final badge = Container(
      padding: EdgeInsets.symmetric(
        horizontal: widget.compact ? 5.5 : 7.5,
        vertical: widget.compact ? 2.0 : 3.0,
      ),
      decoration: BoxDecoration(
        color: const Color(0xF00A1526),
        borderRadius: BorderRadius.circular(widget.compact ? 8 : 10),
        border: Border.all(color: const Color(0x6680BAFF), width: 0.85),
        boxShadow: const [
          BoxShadow(
            color: Color(0x66000000),
            blurRadius: 4,
            offset: Offset(0, 1.5),
          ),
          BoxShadow(color: Color(0x2880BAFF), blurRadius: 6, spreadRadius: 0.5),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.play_arrow_rounded,
            size: widget.compact ? 9.5 : 12.0,
            color: const Color(0xFF80BAFF),
          ),
          const SizedBox(width: 2.0),
          Text(
            'AD',
            style: TextStyle(
              fontSize: widget.compact ? 8.0 : 9.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.5,
              color: const Color(0xFF80BAFF),
            ),
          ),
        ],
      ),
    );

    return ScaleTransition(scale: _scaleAnimation, child: badge);
  }
}

/// Wraps an option card or chip with a top-right Ad badge when [locked] is true.
class AdLockOptionWrapper extends StatelessWidget {
  const AdLockOptionWrapper({
    super.key,
    required this.locked,
    required this.child,
    this.compact = true,
    this.badgeTop = 3.0,
    this.badgeRight = 4.0,
    this.trigger,
  });

  final bool locked;
  final Widget child;
  final bool compact;
  final double badgeTop;
  final double badgeRight;
  final Listenable? trigger;

  @override
  Widget build(BuildContext context) {
    if (!locked) return child;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        Positioned(
          top: badgeTop,
          right: badgeRight,
          child: IgnorePointer(
            child: AdOptionBadge(compact: compact, trigger: trigger),
          ),
        ),
      ],
    );
  }
}

/// The compact "watch an ad" pill first used on the Ritual screen. Shared so
/// every rewarded entry point looks like the same control.
class WatchAdButton extends StatelessWidget {
  const WatchAdButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xD91A2943), Color(0xF2142136)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: CompassColors.blueLight.withValues(alpha: 0.5),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: CompassColors.blue.withValues(alpha: 0.3),
                blurRadius: 16,
                spreadRadius: 0.5,
              ),
              const BoxShadow(
                color: Colors.black45,
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.play_circle_filled_rounded,
                size: 16,
                color: CompassColors.blueLight,
              ),
              const SizedBox(width: 7),
              Text(
                l10n.watchAdButton,
                style: const TextStyle(
                  color: CompassColors.text,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Celestial Astral Hourglass icon (`Phương án C2`) used for 3-hour reading
/// cooldown timers and cooldown banners across `HomePage`, `ResultPage`,
/// `RitualPage`, and `ProfilePage`.
///
/// Painted purely with canvas vectors so it stays razor-sharp at any DPI and
/// adapts cleanly to gold, coral, or muted states without falling back to an OS
/// stopwatch emoji or generic Material icon.
class AstralHourglassIcon extends StatelessWidget {
  const AstralHourglassIcon({
    super.key,
    this.size = 16,
    this.color = CompassColors.gold,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(painter: _AstralHourglassPainter(color: color)),
      ),
    );
  }
}

class _AstralHourglassPainter extends CustomPainter {
  const _AstralHourglassPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;
    final cy = h * 0.5;
    final r = w * 0.36;
    final hw = r * 0.80;
    final hh = r * 1.02;

    final strokeWidth = (w * 0.082).clamp(1.05, 1.9);
    final framePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Top & bottom filigree horizontal caps.
    canvas.drawLine(Offset(cx - hw, cy - hh), Offset(cx + hw, cy - hh), framePaint);
    canvas.drawLine(Offset(cx - hw, cy + hh), Offset(cx + hw, cy + hh), framePaint);

    // Tapered hourglass bulbs meeting smoothly at the waist.
    final bulbX = hw * 0.82;
    final bulbs = Path()
      ..moveTo(cx - bulbX, cy - hh)
      ..cubicTo(
        cx - bulbX,
        cy - hh * 0.25,
        cx - w * 0.05,
        cy - hh * 0.14,
        cx,
        cy,
      )
      ..cubicTo(
        cx + w * 0.05,
        cy + hh * 0.14,
        cx + bulbX,
        cy + hh * 0.25,
        cx + bulbX,
        cy + hh,
      )
      ..moveTo(cx + bulbX, cy - hh)
      ..cubicTo(
        cx + bulbX,
        cy - hh * 0.25,
        cx + w * 0.05,
        cy - hh * 0.14,
        cx,
        cy,
      )
      ..cubicTo(
        cx - w * 0.05,
        cy + hh * 0.14,
        cx - bulbX,
        cy + hh * 0.25,
        cx - bulbX,
        cy + hh,
      );
    canvas.drawPath(bulbs, framePaint);

    // Luminous sand mound settling in the lower bulb.
    final mound = Path()
      ..moveTo(cx - hw * 0.58, cy + hh * 0.90)
      ..quadraticBezierTo(cx, cy + hh * 0.42, cx + hw * 0.58, cy + hh * 0.90)
      ..close();
    canvas.drawPath(
      mound,
      Paint()
        ..color = color.withValues(alpha: 0.28)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      mound,
      Paint()
        ..color = color.withValues(alpha: 0.92)
        ..style = PaintingStyle.stroke
        ..strokeWidth = (w * 0.055).clamp(0.85, 1.35)
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // Subtle upper sand trickle hint in upper bulb.
    canvas.drawLine(
      Offset(cx - hw * 0.28, cy - hh * 0.66),
      Offset(cx + hw * 0.28, cy - hh * 0.66),
      Paint()
        ..color = color.withValues(alpha: 0.45)
        ..strokeWidth = (w * 0.055).clamp(0.85, 1.3)
        ..strokeCap = StrokeCap.round,
    );

    // Crisp 4-point celestial star spark at the hourglass waist.
    final starRadius = w * 0.115;
    final starColor = Color.lerp(color, const Color(0xFFFFF5D6), 0.65)!;
    final starPath = Path()
      ..moveTo(cx, cy - starRadius)
      ..quadraticBezierTo(cx, cy, cx + starRadius, cy)
      ..quadraticBezierTo(cx, cy, cx, cy + starRadius)
      ..quadraticBezierTo(cx, cy, cx - starRadius, cy)
      ..quadraticBezierTo(cx, cy, cx, cy - starRadius)
      ..close();
    canvas.drawCircle(
      Offset(cx, cy),
      starRadius * 1.1,
      Paint()..color = color.withValues(alpha: 0.25),
    );
    canvas.drawPath(starPath, Paint()..color = starColor);
  }

  @override
  bool shouldRepaint(covariant _AstralHourglassPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Top floating status/ad notice shared across screens (Home, Ritual, Result).
///
/// Always sits in a [Stack] above scrollable content via [IgnorePointer] so it
/// never shifts layout, never blocks taps underneath, never queues repeated
/// SnackBars on rapid taps, and never covers bottom [AdBannerSlot]s.
class CelestialFloatingNotice extends StatelessWidget {
  const CelestialFloatingNotice({
    super.key,
    required this.message,
    required this.opacity,
    required this.position,
    this.top = 0,
    this.noticeKey,
    this.iconKey,
    this.isSuccess = false,
    this.isWarning = false,
  });

  final String message;
  final Animation<double> opacity;
  final Animation<Offset> position;
  final double top;
  final Key? noticeKey;
  final Key? iconKey;
  final bool isSuccess;
  final bool isWarning;

  @override
  Widget build(BuildContext context) {
    final accentColor = isSuccess
        ? CompassColors.gold
        : isWarning
        ? const Color(0xFFE27C7C)
        : CompassColors.gold;

    return Positioned(
      left: 0,
      right: 0,
      top: top,
      child: IgnorePointer(
        child: FadeTransition(
          opacity: opacity,
          child: SlideTransition(
            position: position,
            child: Semantics(
              container: true,
              liveRegion: true,
              label: message,
              excludeSemantics: true,
              child: Container(
                key: noticeKey,
                margin: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: CompassColors.raised,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isWarning
                        ? const Color(0xFFE27C7C).withValues(alpha: 0.45)
                        : CompassColors.line,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x66000000),
                      blurRadius: 18,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 1),
                      child: isSuccess
                          ? Icon(
                              Icons.auto_awesome,
                              size: 18,
                              color: accentColor,
                            )
                          : AstralHourglassIcon(
                              key: iconKey,
                              size: 18,
                              color: accentColor,
                            ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        message,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: CompassColors.text,
                          height: 1.35,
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
