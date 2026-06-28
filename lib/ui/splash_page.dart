import 'dart:async';
import 'dart:ui';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key, required this.onFinished});

  final VoidCallback onFinished;

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  static const _totalSplashDuration = Duration(seconds: 8);
  static const _revealDuration = Duration(milliseconds: 4500);
  static const _imagePath = 'assets/Shield.webp';
  static const _audioAssetPath = 'audio/boszi-admin.mp3';

  late final AnimationController _revealController;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _blurAnimation;
  late final AudioPlayer _audioPlayer;
  Timer? _finishTimer;

  @override
  void initState() {
    super.initState();

    _revealController = AnimationController(
      vsync: this,
      duration: _revealDuration,
    )..forward();

    _audioPlayer = AudioPlayer();
    unawaited(_startSplashAudio());

    _scaleAnimation = Tween<double>(begin: 0.12, end: 1.0).animate(
      CurvedAnimation(parent: _revealController, curve: Curves.easeOutCubic),
    );

    _blurAnimation = Tween<double>(begin: 26.0, end: 0.0).animate(
      CurvedAnimation(parent: _revealController, curve: Curves.easeOut),
    );

    _finishTimer = Timer(_totalSplashDuration, () {
      if (!mounted) {
        return;
      }
      widget.onFinished();
    });
  }

  @override
  void dispose() {
    _finishTimer?.cancel();
    unawaited(_audioPlayer.stop());
    _audioPlayer.dispose();
    _revealController.dispose();
    super.dispose();
  }

  Future<void> _startSplashAudio() async {
    try {
      await _audioPlayer.setReleaseMode(ReleaseMode.stop);
      await _audioPlayer.play(AssetSource(_audioAssetPath));
    } catch (_) {
      // If audio fails on a platform/device, keep splash animation functional.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0F1116), Color(0xFF171B22), Color(0xFF1D222B)],
          ),
        ),
        child: Center(
          child: AnimatedBuilder(
            animation: _revealController,
            builder: (context, child) {
              return Transform.scale(
                scale: _scaleAnimation.value,
                child: ImageFiltered(
                  imageFilter: ImageFilter.blur(
                    sigmaX: _blurAnimation.value,
                    sigmaY: _blurAnimation.value,
                  ),
                  child: child,
                ),
              );
            },
            child: Image.asset(
              _imagePath,
              fit: BoxFit.contain,
              width: MediaQuery.of(context).size.width * 0.62,
            ),
          ),
        ),
      ),
    );
  }
}
