import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/note.dart';
import '../themes/app_themes.dart';

/// Base class for completion animation state
class CompletionAnimationState {
  bool isAnimating = false;
  bool shouldMarkComplete = false;

  void startAnimation(VoidCallback onComplete) {
    isAnimating = true;
    // Animation duration + buffer time before marking complete
    Future.delayed(const Duration(milliseconds: 600), () {
      isAnimating = false;
      shouldMarkComplete = true;
      onComplete();
    });
  }
}

/// Chalkboard completion animation - eraser wipe effect
class ChalkboardCompletionAnimation extends StatefulWidget {
  final Note note;
  final Widget child;
  final VoidCallback onAnimationComplete;
  final bool startAnimation;

  const ChalkboardCompletionAnimation({
    super.key,
    required this.note,
    required this.child,
    required this.onAnimationComplete,
    this.startAnimation = false,
  });

  @override
  State<ChalkboardCompletionAnimation> createState() => _ChalkboardCompletionAnimationState();
}

class _ChalkboardCompletionAnimationState extends State<ChalkboardCompletionAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _wipeAnimation;
  bool _showErased = false;
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _wipeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() => _showErased = true);
        Future.delayed(const Duration(milliseconds: 200), () {
          widget.onAnimationComplete();
        });
      }
    });

    if (widget.startAnimation) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(ChalkboardCompletionAnimation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.startAnimation && !oldWidget.startAnimation && !_controller.isAnimating) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_showErased) {
      return _buildErasedNote();
    }

    return AnimatedBuilder(
      animation: _wipeAnimation,
      builder: (context, child) {
        return Stack(
          children: [
            // Original note
            widget.child,
            // Chalk dust overlay
            if (_wipeAnimation.value > 0)
              Positioned.fill(
                child: ClipRect(
                  child: CustomPaint(
                    painter: ChalkErasePainter(
                      progress: _wipeAnimation.value,
                      random: _random,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildErasedNote() {
    return Stack(
      children: [
        // Faded chalk outline
        Positioned.fill(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (widget.note.title.isNotEmpty) ...[
                  Text(
                    widget.note.title,
                    style: GoogleFonts.gochiHand(
                      fontSize: 24,
                      color: Colors.white.withValues(alpha: 0.15),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(height: 1, color: Colors.white.withValues(alpha: 0.1)),
                  const SizedBox(height: 16),
                ],
                Text(
                  widget.note.content,
                  style: GoogleFonts.gochiHand(
                    fontSize: 18,
                    color: Colors.white.withValues(alpha: 0.1),
                  ),
                ),
              ],
            ),
          ),
        ),
        // Chalk dust particles
        ...List.generate(8, (index) {
          final x = _random.nextDouble() * 280;
          final y = _random.nextDouble() * 180 + 20;
          return Positioned(
            left: x,
            top: y,
            child: Container(
              width: 20 + _random.nextDouble() * 30,
              height: 3,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1 + _random.nextDouble() * 0.1),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          );
        }),
      ],
    );
  }
}

class ChalkErasePainter extends CustomPainter {
  final double progress;
  final Random random;

  ChalkErasePainter({required this.progress, required this.random});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF2D3436)
      ..style = PaintingStyle.fill;

    // Create irregular wipe edge
    final path = Path();
    final startX = size.width * progress;

    path.moveTo(startX, 0);
    // Irregular bottom edge
    for (double y = 0; y <= size.height; y += 10) {
      final offset = (random.nextDouble() - 0.5) * 15;
      path.lineTo(startX + offset, y);
    }
    path.lineTo(size.width, size.height);
    path.lineTo(size.width, 0);
    path.close();

    canvas.drawPath(path, paint);

    // Draw chalk dust
    final dustPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.15)
      ..style = PaintingStyle.fill;

    for (int i = 0; i < 20; i++) {
      final x = startX + random.nextDouble() * (size.width - startX) * 0.5;
      final y = random.nextDouble() * size.height;
      final w = 5 + random.nextDouble() * 20;
      final h = 2 + random.nextDouble() * 4;
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), const Radius.circular(2)),
        dustPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant ChalkErasePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

/// Fridge completion animation - magnet pull up and shrink
class FridgeCompletionAnimation extends StatefulWidget {
  final Note note;
  final Widget child;
  final VoidCallback onAnimationComplete;
  final bool startAnimation;

  const FridgeCompletionAnimation({
    super.key,
    required this.note,
    required this.child,
    required this.onAnimationComplete,
    this.startAnimation = false,
  });

  @override
  State<FridgeCompletionAnimation> createState() => _FridgeCompletionAnimationState();
}

class _FridgeCompletionAnimationState extends State<FridgeCompletionAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _floatAnimation;
  late Animation<double> _shrinkAnimation;
  late Animation<double> _rotateAnimation;
  late Animation<double> _fadeAnimation;
  bool _isAnimating = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _floatAnimation = Tween<double>(begin: 0, end: -150).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _shrinkAnimation = Tween<double>(begin: 1.0, end: 0.3).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );

    _rotateAnimation = Tween<double>(begin: 0, end: 0.2).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _fadeAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.5, 1.0)),
    );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onAnimationComplete();
      }
    });

    if (widget.startAnimation) {
      _isAnimating = true;
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(FridgeCompletionAnimation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.startAnimation && !oldWidget.startAnimation && !_isAnimating) {
      setState(() => _isAnimating = true);
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isAnimating) return widget.child;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _floatAnimation.value),
          child: Transform.scale(
            scale: _shrinkAnimation.value,
            child: Transform.rotate(
              angle: _rotateAnimation.value,
              child: Opacity(
                opacity: _fadeAnimation.value,
                child: widget.child,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Corkboard completion animation - pin removal then note float away
class CorkboardCompletionAnimation extends StatefulWidget {
  final Note note;
  final Widget child;
  final VoidCallback onAnimationComplete;
  final bool startAnimation;

  const CorkboardCompletionAnimation({
    super.key,
    required this.note,
    required this.child,
    required this.onAnimationComplete,
    this.startAnimation = false,
  });

  @override
  State<CorkboardCompletionAnimation> createState() => _CorkboardCompletionAnimationState();
}

class _CorkboardCompletionAnimationState extends State<CorkboardCompletionAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _pinScaleAnimation;
  late Animation<double> _noteFloatAnimation;
  late Animation<double> _noteRotateAnimation;
  late Animation<double> _noteOpacityAnimation;
  bool _pinRemoved = false;
  bool _noteAnimating = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _pinScaleAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.3), weight: 30),
      TweenSequenceItem(tween: Tween(begin: 1.3, end: 0.0), weight: 70),
    ]).animate(CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.3, curve: Curves.easeOut),
    ));

    _noteFloatAnimation = Tween<double>(begin: 0, end: -100).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.3, 1.0, curve: Curves.easeOut),
      ),
    );

    _noteRotateAnimation = Tween<double>(begin: 0, end: 0.15).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.3, 1.0, curve: Curves.easeOut),
      ),
    );

    _noteOpacityAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.6, 1.0, curve: Curves.easeOut),
      ),
    );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onAnimationComplete();
      }
    });

    if (widget.startAnimation) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(CorkboardCompletionAnimation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.startAnimation && !oldWidget.startAnimation && !_controller.isAnimating) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final progress = _controller.value;

        return Stack(
          clipBehavior: Clip.none,
          children: [
            // Note with float animation
            Transform.translate(
              offset: Offset(0, _noteFloatAnimation.value),
              child: Transform.rotate(
                angle: _noteRotateAnimation.value,
                child: Opacity(
                  opacity: _noteOpacityAnimation.value,
                  child: child,
                ),
              ),
            ),
            // Pin with scale animation (shows first)
            if (progress < 0.4)
              Positioned(
                top: -8,
                left: 130,
                child: Transform.scale(
                  scale: _pinScaleAnimation.value,
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      color: progress < 0.3 ? const Color(0xFFf95630) : Colors.transparent,
                      shape: BoxShape.circle,
                      boxShadow: progress < 0.3
                          ? [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.2),
                                blurRadius: 2,
                              ),
                            ]
                          : null,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
      child: widget.child,
    );
  }
}

/// Wooden Desk completion animation - wind blow effect
class WoodenDeskCompletionAnimation extends StatefulWidget {
  final Note note;
  final Widget child;
  final VoidCallback onAnimationComplete;
  final bool startAnimation;

  const WoodenDeskCompletionAnimation({
    super.key,
    required this.note,
    required this.child,
    required this.onAnimationComplete,
    this.startAnimation = false,
  });

  @override
  State<WoodenDeskCompletionAnimation> createState() => _WoodenDeskCompletionAnimationState();
}

class _WoodenDeskCompletionAnimationState extends State<WoodenDeskCompletionAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _translateXAnimation;
  late Animation<double> _translateYAnimation;
  late Animation<double> _opacityAnimation;
  late Animation<double> _waveAnimation;
  bool _isAnimating = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _translateXAnimation = Tween<double>(begin: 0, end: 200).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _translateYAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: -20), weight: 25),
      TweenSequenceItem(tween: Tween(begin: -20, end: 10), weight: 25),
      TweenSequenceItem(tween: Tween(begin: 10, end: -5), weight: 25),
      TweenSequenceItem(tween: Tween(begin: -5, end: 0), weight: 25),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _opacityAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.4, 1.0)),
    );

    _waveAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onAnimationComplete();
      }
    });

    if (widget.startAnimation) {
      _isAnimating = true;
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(WoodenDeskCompletionAnimation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.startAnimation && !oldWidget.startAnimation && !_isAnimating) {
      setState(() => _isAnimating = true);
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isAnimating) return widget.child;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(_translateXAnimation.value, _translateYAnimation.value),
          child: Opacity(
            opacity: _opacityAnimation.value,
            child: Transform(
              alignment: Alignment.centerLeft,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.001)
                ..rotateY(sin(_waveAnimation.value * pi * 2) * 0.05),
              child: child,
            ),
          ),
        );
      },
      child: widget.child,
    );
  }
}

/// Minimalist Tech completion animation - pixel dissolve effect
class MinimalistTechCompletionAnimation extends StatefulWidget {
  final Note note;
  final Widget child;
  final VoidCallback onAnimationComplete;
  final bool startAnimation;

  const MinimalistTechCompletionAnimation({
    super.key,
    required this.note,
    required this.child,
    required this.onAnimationComplete,
    this.startAnimation = false,
  });

  @override
  State<MinimalistTechCompletionAnimation> createState() => _MinimalistTechCompletionAnimationState();
}

class _MinimalistTechCompletionAnimationState extends State<MinimalistTechCompletionAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final Random _random = Random();
  late List<_PixelParticle> _particles;
  bool _isAnimating = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    // Generate pixel particles
    _particles = List.generate(60, (index) {
      return _PixelParticle(
        x: _random.nextDouble() * 280,
        y: _random.nextDouble() * 180,
        size: 8 + _random.nextDouble() * 16,
        delay: _random.nextDouble() * 0.3,
        directionX: (_random.nextDouble() - 0.5) * 100,
        directionY: -50 - _random.nextDouble() * 100,
      );
    });

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onAnimationComplete();
      }
    });

    if (widget.startAnimation) {
      _isAnimating = true;
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(MinimalistTechCompletionAnimation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.startAnimation && !oldWidget.startAnimation && !_isAnimating) {
      setState(() => _isAnimating = true);
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isAnimating) return widget.child;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Stack(
          children: [
            // Dissolving note
            if (_controller.value < 0.5)
              Opacity(
                opacity: 1 - (_controller.value * 2),
                child: child,
              ),
            // Pixel particles
            ..._particles.map((particle) {
              final adjustedProgress = (_controller.value - particle.delay).clamp(0.0, 1.0);
              if (adjustedProgress <= 0) return const SizedBox.shrink();

              final progress = Curves.easeOut.transform(adjustedProgress);
              final x = particle.x + particle.directionX * progress;
              final y = particle.y + particle.directionY * progress;
              final opacity = (1 - progress).clamp(0.0, 1.0);
              final scale = 1 - (progress * 0.5);

              return Positioned(
                left: x,
                top: y,
                child: Opacity(
                  opacity: opacity,
                  child: Transform.scale(
                    scale: scale,
                    child: Container(
                      width: particle.size,
                      height: particle.size,
                      decoration: BoxDecoration(
                        color: const Color(0xFFfec330).withValues(alpha: 0.8),
                        borderRadius: BorderRadius.circular(2),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFfec330).withValues(alpha: 0.5),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ],
        );
      },
      child: widget.child,
    );
  }
}

class _PixelParticle {
  final double x;
  final double y;
  final double size;
  final double delay;
  final double directionX;
  final double directionY;

  _PixelParticle({
    required this.x,
    required this.y,
    required this.size,
    required this.delay,
    required this.directionX,
    required this.directionY,
  });
}

/// Paper Cork completion animation - corner tear and curl effect
class PaperCorkCompletionAnimation extends StatefulWidget {
  final Note note;
  final Widget child;
  final VoidCallback onAnimationComplete;
  final bool startAnimation;

  const PaperCorkCompletionAnimation({
    super.key,
    required this.note,
    required this.child,
    required this.onAnimationComplete,
    this.startAnimation = false,
  });

  @override
  State<PaperCorkCompletionAnimation> createState() => _PaperCorkCompletionAnimationState();
}

class _PaperCorkCompletionAnimationState extends State<PaperCorkCompletionAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _curlAnimation;
  late Animation<double> _shrinkAnimation;
  late Animation<double> _fadeAnimation;
  bool _isAnimating = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _curlAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _shrinkAnimation = Tween<double>(begin: 1.0, end: 0.6).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );

    _fadeAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.5, 1.0)),
    );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onAnimationComplete();
      }
    });

    if (widget.startAnimation) {
      _isAnimating = true;
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(PaperCorkCompletionAnimation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.startAnimation && !oldWidget.startAnimation && !_isAnimating) {
      setState(() => _isAnimating = true);
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isAnimating) return widget.child;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.scale(
          scale: _shrinkAnimation.value,
          child: Opacity(
            opacity: _fadeAnimation.value,
            child: Stack(
              children: [
                child!,
                // Corner curl overlay
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: CustomPaint(
                    size: const Size(60, 60),
                    painter: CornerCurlPainter(progress: _curlAnimation.value),
                  ),
                ),
              ],
            ),
          ),
        );
      },
      child: widget.child,
    );
  }
}

class CornerCurlPainter extends CustomPainter {
  final double progress;

  CornerCurlPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;

    final path = Path();
    final curlSize = size.width * progress;

    // Back of curled corner
    final backPaint = Paint()
      ..color = const Color(0xFFfec330).withValues(alpha: 0.7)
      ..style = PaintingStyle.fill;

    path.moveTo(size.width, size.height);
    path.lineTo(size.width - curlSize, size.height);
    path.quadraticBezierTo(
      size.width - curlSize * 0.5,
      size.height - curlSize * 0.3,
      size.width,
      size.height - curlSize,
    );
    path.close();

    canvas.drawPath(path, backPaint);

    // Curl shadow
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.1 * progress)
      ..style = PaintingStyle.fill;

    canvas.drawRect(
      Rect.fromLTWH(size.width - curlSize, size.height - 2, curlSize, 2),
      shadowPaint,
    );

    // Torn edge effect
    if (progress > 0.3) {
      final tearPaint = Paint()
        ..color = const Color(0xFFfdf8f6).withValues(alpha: 0.5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1;

      final tearPath = Path();
      tearPath.moveTo(size.width - curlSize, size.height);
      for (double i = 0; i < curlSize; i += 5) {
        tearPath.lineTo(
          size.width - curlSize + i,
          size.height - 2 - (i % 3),
        );
      }
      canvas.drawPath(tearPath, tearPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CornerCurlPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

/// Wrapper widget that applies theme-specific completion animation
class AnimatedNoteCard extends StatefulWidget {
  final Note note;
  final AppTheme theme;
  final Widget child;
  final VoidCallback onComplete;

  const AnimatedNoteCard({
    super.key,
    required this.note,
    required this.theme,
    required this.child,
    required this.onComplete,
  });

  @override
  State<AnimatedNoteCard> createState() => _AnimatedNoteCardState();
}

class _AnimatedNoteCardState extends State<AnimatedNoteCard> {
  bool _localIsCompleted = false;

  @override
  void initState() {
    super.initState();
    _localIsCompleted = widget.note.isCompleted;
  }

  @override
  void didUpdateWidget(AnimatedNoteCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    // When note becomes completed, trigger animation
    if (widget.note.isCompleted && !_localIsCompleted) {
      _localIsCompleted = true;
    } else if (!widget.note.isCompleted && _localIsCompleted) {
      _localIsCompleted = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    switch (widget.theme.id) {
      case AppThemeId.chalkboard:
        return ChalkboardCompletionAnimation(
          note: widget.note,
          child: widget.child,
          onAnimationComplete: widget.onComplete,
        );
      case AppThemeId.fridgeBoard:
        return FridgeCompletionAnimation(
          note: widget.note,
          child: widget.child,
          onAnimationComplete: widget.onComplete,
        );
      case AppThemeId.corkboard:
        return CorkboardCompletionAnimation(
          note: widget.note,
          child: widget.child,
          onAnimationComplete: widget.onComplete,
        );
      case AppThemeId.woodenDesk:
        return WoodenDeskCompletionAnimation(
          note: widget.note,
          child: widget.child,
          onAnimationComplete: widget.onComplete,
        );
      case AppThemeId.minimalistTech:
        return MinimalistTechCompletionAnimation(
          note: widget.note,
          child: widget.child,
          onAnimationComplete: widget.onComplete,
        );
      case AppThemeId.paperCork:
        return PaperCorkCompletionAnimation(
          note: widget.note,
          child: widget.child,
          onAnimationComplete: widget.onComplete,
        );
    }
  }
}
