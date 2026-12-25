import 'dart:async';
import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../app_state.dart';
import '../../widgets/characters/creature_painter.dart';
import '../home/home_screen.dart';

/// Colourful animated splash screen with unique logo, rainbow, animals, birds,
/// butterflies, stars, flowers, and musical notes.
class SplashScreen extends StatefulWidget {
  final AppController controller;
  final bool autoNavigate;
  const SplashScreen({super.key, required this.controller, this.autoNavigate = true});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _floatCtrl;
  Timer? _navTimer;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _floatCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200));
    if (!widget.controller.prefs.reducedMotion) {
      _floatCtrl.repeat(reverse: true);
    }
    if (widget.autoNavigate) {
      _navTimer = Timer(const Duration(milliseconds: 2600), _goHome);
    }
  }

  void _goHome() {
    if (_navigated || !mounted) return;
    _navigated = true;
    _navTimer?.cancel();
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, _, _) => HomeScreen(controller: widget.controller),
        transitionsBuilder: (_, anim, _, child) => FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 420),
      ),
    );
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    _floatCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.controller.strings;
    return Scaffold(
      body: GestureDetector(
        onTap: _goHome,
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF7FD8F5), Color(0xFFFFF4D6), Color(0xFFC8F0C4)],
            ),
          ),
          child: SafeArea(
            child: AnimatedBuilder(
              animation: _floatCtrl,
              builder: (context, _) {
                final dy = widget.controller.prefs.reducedMotion
                    ? 0.0
                    : math.sin(_floatCtrl.value * math.pi) * 8.0;
                return Stack(
                  children: [
                    // Decorative rainbow arch
                    Positioned(
                      top: 26,
                      left: 0,
                      right: 0,
                      child: SizedBox(height: 150, child: CustomPaint(painter: _RainbowArcPainter())),
                    ),
                    // Floating stars, musical notes, flowers, butterfly, birds
                    Positioned(top: 38, left: 26, child: Transform.translate(offset: Offset(0, -dy), child: const Icon(Icons.star_rounded, color: Color(0xFFFFC107), size: 36))),
                    Positioned(top: 52, right: 32, child: Transform.translate(offset: Offset(0, dy), child: const Icon(Icons.music_note_rounded, color: Color(0xFFD9644A), size: 38))),
                    Positioned(top: 120, left: 24, child: Transform.translate(offset: Offset(0, dy * 0.8), child: const CreatureArt(creatureId: 'butterfly', primaryColor: Color(0xFFAB47BC), size: 54))),
                    Positioned(top: 128, right: 20, child: Transform.translate(offset: Offset(0, -dy * 0.8), child: const CreatureArt(creatureId: 'parrot', primaryColor: Color(0xFF3B9B54), size: 56))),
                    Positioned(bottom: 70, left: 18, child: const Icon(Icons.local_florist_rounded, color: Color(0xFFEC407A), size: 38)),
                    Positioned(bottom: 84, right: 24, child: const Icon(Icons.local_florist_rounded, color: Color(0xFFFF9800), size: 36)),
                    Positioned(bottom: 24, left: 32, child: Transform.translate(offset: Offset(0, -dy * 0.5), child: const CreatureArt(creatureId: 'elephant', primaryColor: Color(0xFF5C7C99), size: 68))),
                    Positioned(bottom: 24, right: 32, child: Transform.translate(offset: Offset(0, dy * 0.5), child: const CreatureArt(creatureId: 'rabbit', primaryColor: Color(0xFFD9718A), size: 62))),
                    // Center Logo + Colourful Title
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Transform.translate(
                              offset: Offset(0, -dy * 0.7),
                              child: const RhymesLogoWidget(size: 148),
                            ),
                            const SizedBox(height: 18),
                            const Text(
                              'Rhymes & Rhythms',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 36,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF237A78),
                                letterSpacing: 0.5,
                                shadows: [
                                  Shadow(color: Colors.white, offset: Offset(0, 2), blurRadius: 8),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              s.appSubtitle,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF5D4037),
                              ),
                            ),
                            const SizedBox(height: 22),
                            FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFFD9644A),
                                minimumSize: const Size(176, 56),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                              ),
                              onPressed: _goHome,
                              icon: const Icon(Icons.play_arrow_rounded, size: 30),
                              label: Text(s.startButton, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _RainbowArcPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const colors = [Color(0xFFFF7B7B), Color(0xFFFFBE5C), Color(0xFFFFEE75), Color(0xFF6DD5A0), Color(0xFF69B5F5)];
    final cx = size.width / 2;
    final cy = size.height * 1.15;
    for (var i = 0; i < colors.length; i++) {
      final paint = Paint()
        ..color = colors[i].withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10;
      canvas.drawArc(
        Rect.fromCircle(center: Offset(cx, cy), radius: size.width * 0.44 - i * 11),
        math.pi,
        math.pi,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
