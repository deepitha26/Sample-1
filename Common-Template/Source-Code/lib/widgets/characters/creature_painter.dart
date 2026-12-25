import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../data/models/app_models.dart';

/// Unique colourful app logo combining a rainbow arc, smiling bird, star, and musical notes.
class RhymesLogoWidget extends StatelessWidget {
  final double size;
  const RhymesLogoWidget({super.key, this.size = 132});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _LogoPainter()),
    );
  }
}

class _LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final cy = h / 2;

    // Soft white circular emblem with gentle rainbow arcs
    canvas.drawCircle(Offset(cx, cy), w * 0.48, Paint()..color = Colors.white.withValues(alpha: 0.94));
    const rainbow = [Color(0xFFFF6B6B), Color(0xFFFFB74D), Color(0xFFFFE066), Color(0xFF4ECDC4), Color(0xFF7B6FA8)];
    for (var i = 0; i < rainbow.length; i++) {
      final p = Paint()
        ..color = rainbow[i]
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.045
        ..strokeCap = StrokeCap.round;
      final r = w * (0.39 - i * 0.042);
      canvas.drawArc(Rect.fromCircle(center: Offset(cx, cy + h * 0.08), radius: r), math.pi, math.pi, false, p);
    }

    // Cute singing bird inside emblem
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx - w * 0.02, cy + h * 0.14), width: w * 0.36, height: h * 0.28),
      Paint()..color = const Color(0xFF2E9A62),
    );
    canvas.drawCircle(Offset(cx + w * 0.12, cy + h * 0.04), w * 0.12, Paint()..color = const Color(0xFF2E9A62));
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx - w * 0.06, cy + h * 0.16), width: w * 0.18, height: h * 0.12),
      Paint()..color = const Color(0xFF81D4FA),
    );
    canvas.drawCircle(Offset(cx + w * 0.16, cy + h * 0.02), w * 0.028, Paint()..color = const Color(0xFF263238));
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx + w * 0.26, cy + h * 0.05), width: w * 0.10, height: w * 0.055),
      Paint()..color = const Color(0xFFFFB300),
    );

    // Musical note accents
    final notePaint = Paint()..color = const Color(0xFFD9644A);
    canvas.drawCircle(Offset(cx - w * 0.25, cy - h * 0.02), w * 0.055, notePaint);
    canvas.drawRect(Rect.fromLTWH(cx - w * 0.21, cy - h * 0.22, w * 0.032, h * 0.21), notePaint);
    canvas.drawRect(Rect.fromLTWH(cx - w * 0.21, cy - h * 0.22, w * 0.11, h * 0.045), notePaint);

    // Golden top star
    _drawStar(canvas, Offset(cx + w * 0.24, cy - h * 0.18), w * 0.095, Paint()..color = const Color(0xFFFFC107));
  }

  void _drawStar(Canvas canvas, Offset c, double r, Paint paint) {
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final a = -math.pi / 2 + i * math.pi / 5;
      final rad = i.isEven ? r : r * 0.46;
      final pt = Offset(c.dx + math.cos(a) * rad, c.dy + math.sin(a) * rad);
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Cute friendly animal or bird character drawn cleanly in vector style.
class CreatureArt extends StatelessWidget {
  final String creatureId;
  final Color primaryColor;
  final double size;

  const CreatureArt({
    super.key,
    required this.creatureId,
    required this.primaryColor,
    this.size = 76,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size * 0.9,
      child: CustomPaint(
        painter: _CreaturePainter(creatureId: creatureId, primaryColor: primaryColor),
      ),
    );
  }
}

class _CreaturePainter extends CustomPainter {
  final String creatureId;
  final Color primaryColor;

  _CreaturePainter({required this.creatureId, required this.primaryColor});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final cy = h / 2;
    final dark = Paint()..color = const Color(0xFF263238);
    final white = Paint()..color = Colors.white;
    final blush = Paint()..color = const Color(0xFFFFAB91).withValues(alpha: 0.72);
    final bodyPaint = Paint()..color = primaryColor;

    switch (creatureId) {
      case 'elephant':
        canvas.drawCircle(Offset(cx - w * 0.30, cy - h * 0.04), w * 0.21, Paint()..color = primaryColor.withValues(alpha: 0.85));
        canvas.drawCircle(Offset(cx + w * 0.30, cy - h * 0.04), w * 0.21, Paint()..color = primaryColor.withValues(alpha: 0.85));
        canvas.drawCircle(Offset(cx, cy), w * 0.29, bodyPaint);
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(cx, cy + h * 0.22), width: w * 0.14, height: h * 0.30), Radius.circular(w * 0.07)), bodyPaint);
        break;
      case 'lion':
        for (var i = 0; i < 10; i++) {
          final a = i * math.pi / 5;
          canvas.drawCircle(Offset(cx + math.cos(a) * w * 0.28, cy + math.sin(a) * w * 0.28), w * 0.14, Paint()..color = const Color(0xFFB5651D));
        }
        canvas.drawCircle(Offset(cx, cy), w * 0.28, Paint()..color = const Color(0xFFF6C25B));
        break;
      case 'rabbit':
        canvas.drawOval(Rect.fromCenter(center: Offset(cx - w * 0.14, cy - h * 0.28), width: w * 0.16, height: h * 0.44), bodyPaint);
        canvas.drawOval(Rect.fromCenter(center: Offset(cx + w * 0.14, cy - h * 0.28), width: w * 0.16, height: h * 0.44), bodyPaint);
        canvas.drawOval(Rect.fromCenter(center: Offset(cx - w * 0.14, cy - h * 0.28), width: w * 0.08, height: h * 0.28), Paint()..color = const Color(0xFFFFCDD2));
        canvas.drawOval(Rect.fromCenter(center: Offset(cx + w * 0.14, cy - h * 0.28), width: w * 0.08, height: h * 0.28), Paint()..color = const Color(0xFFFFCDD2));
        canvas.drawCircle(Offset(cx, cy + h * 0.08), w * 0.28, Paint()..color = const Color(0xFFFFF5F7));
        break;
      case 'monkey':
        canvas.drawCircle(Offset(cx - w * 0.30, cy - h * 0.04), w * 0.13, bodyPaint);
        canvas.drawCircle(Offset(cx + w * 0.30, cy - h * 0.04), w * 0.13, bodyPaint);
        canvas.drawCircle(Offset(cx, cy), w * 0.29, bodyPaint);
        canvas.drawOval(Rect.fromCenter(center: Offset(cx, cy + h * 0.08), width: w * 0.40, height: h * 0.32), Paint()..color = const Color(0xFFF2D2B6));
        break;
      case 'cow':
        canvas.drawOval(Rect.fromCenter(center: Offset(cx - w * 0.32, cy - h * 0.12), width: w * 0.22, height: h * 0.12), dark);
        canvas.drawOval(Rect.fromCenter(center: Offset(cx + w * 0.32, cy - h * 0.12), width: w * 0.22, height: h * 0.12), dark);
        canvas.drawCircle(Offset(cx, cy), w * 0.29, white);
        canvas.drawCircle(Offset(cx - w * 0.14, cy - h * 0.16), w * 0.09, dark);
        canvas.drawOval(Rect.fromCenter(center: Offset(cx, cy + h * 0.16), width: w * 0.40, height: h * 0.24), Paint()..color = const Color(0xFFF8BBD0));
        break;
      case 'cat':
        final eL = Path()..moveTo(cx - w * 0.26, cy - h * 0.08)..lineTo(cx - w * 0.28, cy - h * 0.40)..lineTo(cx - w * 0.06, cy - h * 0.24)..close();
        final eR = Path()..moveTo(cx + w * 0.26, cy - h * 0.08)..lineTo(cx + w * 0.28, cy - h * 0.40)..lineTo(cx + w * 0.06, cy - h * 0.24)..close();
        canvas.drawPath(eL, bodyPaint);
        canvas.drawPath(eR, bodyPaint);
        canvas.drawCircle(Offset(cx, cy + h * 0.04), w * 0.29, bodyPaint);
        // whiskers
        final wp = Paint()..color = Colors.white..strokeWidth = 1.8;
        canvas.drawLine(Offset(cx - w * 0.18, cy + h * 0.08), Offset(cx - w * 0.40, cy + h * 0.04), wp);
        canvas.drawLine(Offset(cx - w * 0.18, cy + h * 0.14), Offset(cx - w * 0.40, cy + h * 0.16), wp);
        canvas.drawLine(Offset(cx + w * 0.18, cy + h * 0.08), Offset(cx + w * 0.40, cy + h * 0.04), wp);
        canvas.drawLine(Offset(cx + w * 0.18, cy + h * 0.14), Offset(cx + w * 0.40, cy + h * 0.16), wp);
        break;
      case 'dog':
        canvas.drawOval(Rect.fromCenter(center: Offset(cx - w * 0.28, cy + h * 0.06), width: w * 0.18, height: h * 0.42), Paint()..color = const Color(0xFF6D4C2B));
        canvas.drawOval(Rect.fromCenter(center: Offset(cx + w * 0.28, cy + h * 0.06), width: w * 0.18, height: h * 0.42), Paint()..color = const Color(0xFF6D4C2B));
        canvas.drawCircle(Offset(cx, cy), w * 0.28, bodyPaint);
        canvas.drawCircle(Offset(cx, cy + h * 0.10), w * 0.06, dark);
        break;
      case 'duck':
        canvas.drawCircle(Offset(cx, cy - h * 0.06), w * 0.28, Paint()..color = const Color(0xFFFFD54F));
        canvas.drawOval(Rect.fromCenter(center: Offset(cx, cy + h * 0.14), width: w * 0.28, height: h * 0.14), Paint()..color = const Color(0xFFFB8C00));
        break;
      case 'penguin':
        canvas.drawOval(Rect.fromCenter(center: Offset(cx, cy + h * 0.02), width: w * 0.56, height: h * 0.78), bodyPaint);
        canvas.drawOval(Rect.fromCenter(center: Offset(cx, cy + h * 0.10), width: w * 0.36, height: h * 0.52), white);
        canvas.drawOval(Rect.fromCenter(center: Offset(cx, cy + h * 0.02), width: w * 0.16, height: h * 0.10), Paint()..color = const Color(0xFFFFB300));
        break;
      case 'butterfly':
        canvas.drawOval(Rect.fromCenter(center: Offset(cx - w * 0.22, cy - h * 0.12), width: w * 0.38, height: h * 0.38), Paint()..color = const Color(0xFFEC407A));
        canvas.drawOval(Rect.fromCenter(center: Offset(cx + w * 0.22, cy - h * 0.12), width: w * 0.38, height: h * 0.38), Paint()..color = const Color(0xFFEC407A));
        canvas.drawOval(Rect.fromCenter(center: Offset(cx - w * 0.18, cy + h * 0.18), width: w * 0.30, height: h * 0.30), Paint()..color = const Color(0xFFAB47BC));
        canvas.drawOval(Rect.fromCenter(center: Offset(cx + w * 0.18, cy + h * 0.18), width: w * 0.30, height: h * 0.30), Paint()..color = const Color(0xFFAB47BC));
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(cx, cy + h * 0.04), width: w * 0.12, height: h * 0.56), Radius.circular(w * 0.06)), dark);
        return;
      case 'peacock':
        const feathers = [Color(0xFF1F7FA3), Color(0xFF2E9A62), Color(0xFF4CA6A3), Color(0xFF2E9A62), Color(0xFF1F7FA3)];
        for (var i = 0; i < feathers.length; i++) {
          final a = -math.pi * 0.85 + i * math.pi * 0.175;
          final fx = cx + math.cos(a) * w * 0.32;
          final fy = cy + math.sin(a) * h * 0.30;
          canvas.drawCircle(Offset(fx, fy), w * 0.14, Paint()..color = feathers[i]);
          canvas.drawCircle(Offset(fx, fy), w * 0.055, Paint()..color = const Color(0xFFFFD54F));
        }
        canvas.drawCircle(Offset(cx, cy + h * 0.12), w * 0.24, bodyPaint);
        canvas.drawOval(Rect.fromCenter(center: Offset(cx + w * 0.18, cy + h * 0.14), width: w * 0.16, height: h * 0.09), Paint()..color = const Color(0xFFFFB300));
        break;
      default:
        // Parrot, sparrow, crow, owl, pigeon — charming round songbird!
        if (creatureId == 'owl') {
          canvas.drawOval(Rect.fromCenter(center: Offset(cx, cy + h * 0.04), width: w * 0.58, height: h * 0.68), bodyPaint);
          canvas.drawCircle(Offset(cx - w * 0.12, cy - h * 0.04), w * 0.13, white);
          canvas.drawCircle(Offset(cx + w * 0.12, cy - h * 0.04), w * 0.13, white);
          canvas.drawOval(Rect.fromCenter(center: Offset(cx, cy + h * 0.10), width: w * 0.12, height: h * 0.10), Paint()..color = const Color(0xFFFFB300));
        } else {
          canvas.drawOval(Rect.fromCenter(center: Offset(cx - w * 0.04, cy + h * 0.06), width: w * 0.58, height: h * 0.50), bodyPaint);
          canvas.drawOval(Rect.fromCenter(center: Offset(cx - w * 0.12, cy + h * 0.10), width: w * 0.30, height: h * 0.20), Paint()..color = primaryColor.withValues(alpha: 0.65));
          canvas.drawOval(Rect.fromCenter(center: Offset(cx + w * 0.28, cy + h * 0.02), width: w * 0.20, height: h * 0.11), Paint()..color = creatureId == 'parrot' ? const Color(0xFFFF5252) : const Color(0xFFFFB300));
        }
        break;
    }

    // Friendly universal eyes & smile
    final eyeY = creatureId == 'duck' ? cy - h * 0.12 : (creatureId == 'rabbit' ? cy + h * 0.04 : cy - h * 0.04);
    canvas.drawCircle(Offset(cx - w * 0.11, eyeY), w * 0.042, dark);
    canvas.drawCircle(Offset(cx + w * 0.11, eyeY), w * 0.042, dark);
    canvas.drawCircle(Offset(cx - w * 0.125, eyeY - h * 0.015), w * 0.015, white);
    canvas.drawCircle(Offset(cx + w * 0.095, eyeY - h * 0.015), w * 0.015, white);
    canvas.drawCircle(Offset(cx - w * 0.18, eyeY + h * 0.09), w * 0.04, blush);
    canvas.drawCircle(Offset(cx + w * 0.18, eyeY + h * 0.09), w * 0.04, blush);

    if (creatureId != 'duck' && creatureId != 'owl' && creatureId != 'penguin' && creatureId != 'peacock' && creatureId != 'parrot' && creatureId != 'sparrow' && creatureId != 'crow' && creatureId != 'pigeon') {
      final smile = Paint()
        ..color = const Color(0xFF263238)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCenter(center: Offset(cx, eyeY + h * 0.11), width: w * 0.16, height: w * 0.10),
        0.15 * math.pi,
        0.7 * math.pi,
        false,
        smile,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CreaturePainter oldDelegate) =>
      oldDelegate.creatureId != creatureId || oldDelegate.primaryColor != primaryColor;
}

/// Interactive bounce/flap animated tile for animals & birds.
class InteractiveCreatureTile extends StatefulWidget {
  final CreatureItem creature;
  final String label;
  final String? subtitle;
  final bool reducedMotion;
  final bool isHighlighted;
  final double artSize;
  final VoidCallback onTap;

  const InteractiveCreatureTile({
    super.key,
    required this.creature,
    required this.label,
    this.subtitle,
    this.reducedMotion = false,
    this.isHighlighted = false,
    this.artSize = 74,
    required this.onTap,
  });

  @override
  State<InteractiveCreatureTile> createState() => _InteractiveCreatureTileState();
}

class _InteractiveCreatureTileState extends State<InteractiveCreatureTile>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;
  bool _pop = false;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(vsync: this, duration: const Duration(milliseconds: 340));
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  void _tap() {
    if (!widget.reducedMotion) _anim.forward(from: 0);
    setState(() => _pop = true);
    Future<void>.delayed(const Duration(milliseconds: 240), () {
      if (mounted) setState(() => _pop = false);
    });
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final active = _pop || widget.isHighlighted;
    final isBird = widget.creature.category == CreatureCategory.bird;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Semantics(
      button: true,
      label: '${widget.label}${widget.subtitle != null ? ', ${widget.subtitle}' : ''}',
      child: GestureDetector(
        onTap: _tap,
        child: AnimatedBuilder(
          animation: _anim,
          builder: (context, child) {
            final t = _anim.value;
            final scale = widget.reducedMotion ? 1.0 : 1.0 + math.sin(t * math.pi) * 0.12;
            final lift = widget.reducedMotion ? 0.0 : -math.sin(t * math.pi) * (isBird ? 12.0 : 7.0);
            final tilt = widget.reducedMotion ? 0.0 : math.sin(t * math.pi * 2) * (isBird ? 0.10 : 0.05);
            return Transform.translate(
              offset: Offset(0, lift),
              child: Transform.rotate(
                angle: tilt,
                child: Transform.scale(scale: scale, child: child),
              ),
            );
          },
          child: AnimatedContainer(
            duration: Duration(milliseconds: widget.reducedMotion ? 0 : 150),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            decoration: BoxDecoration(
              color: isDark
                  ? widget.creature.color.withValues(alpha: active ? 0.34 : 0.20)
                  : (active ? widget.creature.color.withValues(alpha: 0.22) : widget.creature.softColor),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: active ? widget.creature.color : widget.creature.color.withValues(alpha: 0.30),
                width: active ? 3.2 : 1.8,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CreatureArt(
                  creatureId: widget.creature.id,
                  primaryColor: widget.creature.color,
                  size: widget.artSize,
                ),
                const SizedBox(height: 4),
                Text(
                  widget.label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontSize: widget.artSize < 62 ? 12 : 14.5,
                        height: 1.2,
                      ),
                ),
                if (widget.subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    widget.subtitle!,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: widget.artSize < 62 ? 10.5 : 12.5,
                      fontWeight: FontWeight.w700,
                      color: widget.creature.color,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
