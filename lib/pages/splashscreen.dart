// ✅ File: lib/pages/splashscreen.dart
import 'dart:async';
import 'package:flutter/material.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    required this.nextPage,
    this.duration = const Duration(seconds: 15), // ✅ CHANGED to 15 seconds
  });

  /// Splash will navigate to this page AFTER reaching 100%
  final Widget nextPage;

  /// Total time to reach 100%
  final Duration duration;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  static const String _versionText = "Mammas Kitchen v.0.0.0";

  // ✅ Your local logo asset (pubspec.yaml must include this path)
  static const String _logoAsset = "assets/logo/Untitled design (3).png";

  // ✅ Your logo image ratio (750x864)
  static const double _logoAspectRatio = 750 / 864;

  Timer? _navDelayTimer;

  late final AnimationController _controller;

  // page animations
  late final Animation<double> _fade;
  late final Animation<Offset> _slideUp;

  // ✅ Logo slow zoom-in (small -> big)
  late final Animation<double> _logoZoom;

  late final Animation<double> _progressAnim;

  // text animations
  late final Animation<double> _titleFade;
  late final Animation<Offset> _titleSlide;
  late final Animation<double> _subtitleFade;
  late final Animation<Offset> _subtitleSlide;

  @override
  void initState() {
    super.initState();

    // ✅ Now the whole splash (and zoom) lasts 15 seconds
    _controller = AnimationController(vsync: this, duration: widget.duration);

    _fade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.00, 0.55, curve: Curves.easeOutCubic),
    );

    _slideUp = Tween<Offset>(
      begin: const Offset(0, 0.10),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.05, 0.65, curve: Curves.easeOutCubic),
      ),
    );

    // ✅ Zoom-in continues smoothly across the full 15 seconds
    _logoZoom = Tween<double>(begin: 0.72, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.00, 1.00, curve: Curves.easeOutCubic),
      ),
    );

    _progressAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );

    _titleFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.12, 0.65, curve: Curves.easeOutCubic),
    );
    _titleSlide = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.12, 0.70, curve: Curves.easeOutCubic),
      ),
    );

    _subtitleFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.22, 0.75, curve: Curves.easeOutCubic),
    );
    _subtitleSlide = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.22, 0.80, curve: Curves.easeOutCubic),
      ),
    );

    _controller.forward();

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _navDelayTimer = Timer(const Duration(milliseconds: 250), () {
          if (!mounted) return;
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => widget.nextPage),
          );
        });
      }
    });
  }

  @override
  void dispose() {
    _navDelayTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const titleColor = Color(0xFF181310);
    const subColor = Color(0xFF8D6E5e);
    const trackColor = Color(0xFFE7DFDA);

    final size = MediaQuery.of(context).size;
    final w = size.width;
    final h = size.height;

    final double sidePad = (w * 0.05).clamp(16.0, 26.0);
    final double cardRadius = (w * 0.04).clamp(14.0, 18.0);

    final double titleSize = (w * 0.085).clamp(26.0, 34.0);
    final double subSize = (w * 0.04).clamp(12.0, 15.0);
    final double versionSize = (w * 0.036).clamp(12.0, 14.0);

    final double topGap = (h * 0.012).clamp(8.0, 14.0);
    final double imgGap = (h * 0.014).clamp(10.0, 18.0);

    final double imgMaxWidth = (w * 0.78).clamp(240.0, 360.0);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: sidePad),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        children: [
                          SizedBox(height: topGap),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: const [SizedBox(height: 36)],
                          ),
                          SizedBox(height: imgGap),
                          FadeTransition(
                            opacity: _fade,
                            child: SlideTransition(
                              position: _slideUp,
                              child: Center(
                                child: ConstrainedBox(
                                  constraints:
                                      BoxConstraints(maxWidth: imgMaxWidth),
                                  child: ClipRRect(
                                    borderRadius:
                                        BorderRadius.circular(cardRadius),
                                    child: Container(
                                      color: Colors.white,
                                      child: AspectRatio(
                                        aspectRatio: _logoAspectRatio,
                                        child: Center(
                                          child: ScaleTransition(
                                            scale: _logoZoom,
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets.all(10),
                                              child: Image.asset(
                                                _logoAsset,
                                                fit: BoxFit.contain,
                                                filterQuality:
                                                    FilterQuality.high,
                                                errorBuilder: (context, error,
                                                    stackTrace) {
                                                  return Container(
                                                    color: const Color(
                                                        0xFFF2F2F2),
                                                    child: const Center(
                                                      child: Icon(
                                                        Icons
                                                            .broken_image_outlined,
                                                        size: 30,
                                                      ),
                                                    ),
                                                  );
                                                },
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          FadeTransition(
                            opacity: _titleFade,
                            child: SlideTransition(
                              position: _titleSlide,
                              child: Text(
                                "Mumma's Kitchen",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: titleColor,
                                  fontSize: titleSize,
                                  fontWeight: FontWeight.w800,
                                  height: 1.12,
                                  letterSpacing: -0.4,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          FadeTransition(
                            opacity: _subtitleFade,
                            child: SlideTransition(
                              position: _subtitleSlide,
                              child: Text(
                                "Taste the Love",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: subColor,
                                  fontSize: subSize,
                                  fontWeight: FontWeight.w400,
                                  height: 1.3,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 16, bottom: 18),
                        child: AnimatedBuilder(
                          animation: _controller,
                          builder: (context, _) {
                            final double p =
                                _progressAnim.value.clamp(0.0, 1.0);
                            final int percent = (p * 100).round();

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Text(
                                      "$percent",
                                      style: const TextStyle(
                                        color: titleColor,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Container(
                                    height: 8,
                                    color: trackColor,
                                    child: Align(
                                      alignment: Alignment.centerLeft,
                                      child: FractionallySizedBox(
                                        widthFactor: p,
                                        child: Container(
                                          height: 8,
                                          color: titleColor,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                FadeTransition(
                                  opacity: _fade,
                                  child: Text(
                                    _versionText,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: subColor,
                                      fontSize: versionSize,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
