import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../data/models/app_models.dart';

/// Colourful CustomPainter artwork for all 7 musical instruments.
class InstrumentArt extends StatelessWidget {
  final InstrumentId instrumentId;
  final Color color;
  final double size;

  const InstrumentArt({
    super.key,
    required this.instrumentId,
    required this.color,
    this.size = 76,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size * 0.84,
      child: CustomPaint(painter: _InstrumentPainter(id: instrumentId, color: color)),
    );
  }
}

class _InstrumentPainter extends CustomPainter {
  final InstrumentId id;
  final Color color;
  _InstrumentPainter({required this.id, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final cy = h / 2;
    final dark = Paint()..color = const Color(0xFF263238);

    switch (id) {
      case InstrumentId.piano:
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(cx, cy), width: w * 0.86, height: h * 0.62), Radius.circular(w * 0.08)), Paint()..color = color);
        final keyW = w * 0.14;
        for (var i = 0; i < 5; i++) {
          final x = cx - w * 0.35 + i * keyW;
          canvas.drawRect(Rect.fromLTWH(x, cy - h * 0.22, keyW - 2, h * 0.46), Paint()..color = Colors.white);
          if (i == 0 || i == 1 || i == 3) {
            canvas.drawRect(Rect.fromLTWH(x + keyW * 0.62, cy - h * 0.22, keyW * 0.52, h * 0.28), dark);
          }
        }
        break;
      case InstrumentId.drums:
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(cx, cy + h * 0.08), width: w * 0.72, height: h * 0.56), Radius.circular(w * 0.12)), Paint()..color = color);
        final zig = Path()
          ..moveTo(cx - w * 0.26, cy + h * 0.26)
          ..lineTo(cx - w * 0.10, cy + h * 0.02)
          ..lineTo(cx + w * 0.06, cy + h * 0.26)
          ..lineTo(cx + w * 0.22, cy + h * 0.02);
        canvas.drawPath(zig, Paint()..color = const Color(0xFFFFE0B2)..style = PaintingStyle.stroke..strokeWidth = 3.2);
        canvas.drawOval(Rect.fromCenter(center: Offset(cx, cy - h * 0.18), width: w * 0.72, height: h * 0.24), Paint()..color = const Color(0xFFFFF3E0));
        break;
      case InstrumentId.guitar:
        canvas.save();
        canvas.translate(cx, cy);
        canvas.rotate(-0.45);
        canvas.drawCircle(Offset(-w * 0.14, h * 0.12), w * 0.22, Paint()..color = color);
        canvas.drawCircle(Offset(w * 0.02, h * 0.00), w * 0.16, Paint()..color = color);
        canvas.drawRect(Rect.fromLTWH(w * 0.06, -h * 0.06, w * 0.34, h * 0.10), Paint()..color = const Color(0xFF5D4037));
        canvas.drawCircle(Offset(-w * 0.08, h * 0.06), w * 0.075, dark);
        canvas.restore();
        break;
      case InstrumentId.flute:
        canvas.save();
        canvas.translate(cx, cy);
        canvas.rotate(-0.35);
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: w * 0.88, height: h * 0.20), Radius.circular(w * 0.10)), Paint()..color = color);
        for (var i = -2; i <= 2; i++) {
          canvas.drawCircle(Offset(i * w * 0.12, 0), w * 0.032, Paint()..color = Colors.white.withValues(alpha: 0.9));
        }
        canvas.restore();
        break;
      case InstrumentId.xylophone:
        const bars = [Color(0xFFE87A5D), Color(0xFFF2B84B), Color(0xFF2E9A62), Color(0xFF3282A8), Color(0xFF7B6FA8)];
        final bw = w * 0.14;
        for (var i = 0; i < 5; i++) {
          final bx = cx - w * 0.34 + i * (bw + 3);
          final bh = h * (0.76 - i * 0.09);
          canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(bx, cy), width: bw, height: bh), Radius.circular(w * 0.04)), Paint()..color = bars[i]);
        }
        break;
      case InstrumentId.bells:
        final bell = Path()
          ..moveTo(cx - w * 0.30, cy + h * 0.22)
          ..quadraticBezierTo(cx - w * 0.26, cy - h * 0.28, cx, cy - h * 0.28)
          ..quadraticBezierTo(cx + w * 0.26, cy - h * 0.28, cx + w * 0.30, cy + h * 0.22)
          ..close();
        canvas.drawPath(bell, Paint()..color = color);
        canvas.drawOval(Rect.fromCenter(center: Offset(cx, cy + h * 0.22), width: w * 0.68, height: h * 0.16), Paint()..color = const Color(0xFFC98B18));
        canvas.drawCircle(Offset(cx, cy + h * 0.32), w * 0.08, Paint()..color = const Color(0xFFFFF3B0));
        break;
      case InstrumentId.tambourine:
        canvas.drawCircle(Offset(cx, cy), w * 0.34, Paint()..color = color..style = PaintingStyle.stroke..strokeWidth = w * 0.11);
        canvas.drawCircle(Offset(cx, cy), w * 0.28, Paint()..color = const Color(0xFFFFF8E1));
        for (var i = 0; i < 6; i++) {
          final a = i * math.pi / 3;
          canvas.drawCircle(Offset(cx + math.cos(a) * w * 0.35, cy + math.sin(a) * w * 0.35), w * 0.07, Paint()..color = const Color(0xFFFFC107));
        }
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _InstrumentPainter oldDelegate) =>
      oldDelegate.id != id || oldDelegate.color != color;
}

class InteractiveInstrumentTile extends StatefulWidget {
  final InstrumentItem instrument;
  final String label;
  final String? soundHint;
  final bool reducedMotion;
  final bool isHighlighted;
  final double artSize;
  final VoidCallback onTap;

  const InteractiveInstrumentTile({
    super.key,
    required this.instrument,
    required this.label,
    this.soundHint,
    this.reducedMotion = false,
    this.isHighlighted = false,
    this.artSize = 76,
    required this.onTap,
  });

  @override
  State<InteractiveInstrumentTile> createState() => _InteractiveInstrumentTileState();
}

class _InteractiveInstrumentTileState extends State<InteractiveInstrumentTile>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bounce;
  bool _flash = false;

  @override
  void initState() {
    super.initState();
    _bounce = AnimationController(vsync: this, duration: const Duration(milliseconds: 260));
  }

  @override
  void dispose() {
    _bounce.dispose();
    super.dispose();
  }

  void _handleTap() {
    if (!widget.reducedMotion) _bounce.forward(from: 0);
    setState(() => _flash = true);
    Future<void>.delayed(const Duration(milliseconds: 220), () {
      if (mounted) setState(() => _flash = false);
    });
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final active = _flash || widget.isHighlighted;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Semantics(
      button: true,
      label: widget.label,
      child: GestureDetector(
        onTap: _handleTap,
        child: AnimatedBuilder(
          animation: _bounce,
          builder: (context, child) {
            final t = _bounce.value;
            final scale = widget.reducedMotion ? 1.0 : 1.0 + math.sin(t * math.pi) * 0.11;
            return Transform.scale(scale: scale, child: child);
          },
          child: AnimatedContainer(
            duration: Duration(milliseconds: widget.reducedMotion ? 0 : 140),
            padding: EdgeInsets.all(widget.artSize < 64 ? 6 : 10),
            decoration: BoxDecoration(
              color: isDark
                  ? widget.instrument.color.withValues(alpha: active ? 0.34 : 0.20)
                  : (active ? widget.instrument.color.withValues(alpha: 0.24) : widget.instrument.softColor),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: active ? widget.instrument.color : widget.instrument.color.withValues(alpha: 0.30),
                width: active ? 3.5 : 2,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                InstrumentArt(
                  instrumentId: widget.instrument.id,
                  color: widget.instrument.color,
                  size: widget.artSize,
                ),
                SizedBox(height: widget.artSize < 64 ? 3 : 6),
                Text(
                  widget.label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontSize: widget.artSize < 64 ? 12 : 14.5,
                        height: 1.15,
                      ),
                ),
                if (widget.soundHint != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    widget.soundHint!,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: widget.instrument.color),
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
