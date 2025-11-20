// lib/views/splash_view.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'home_view.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> with TickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _textFadeAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    _scaleAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.7, curve: Curves.elasticOut),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.5, curve: Curves.easeIn),
    );

    _textFadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.6, 1.0, curve: Curves.easeIn),
    );

    _controller.forward();

    Future.delayed(const Duration(seconds: 3), () {
      Get.off(() => HomeView(), transition: Transition.fadeIn);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildLogo(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      height: 120,
      width: 120,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: colors.surface,
        boxShadow: [
          BoxShadow(
            color: colors.primary.withOpacity(0.22),
            blurRadius: 20,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Icon(
        Icons.auto_stories_rounded,
        size: 70,
        color: colors.primary,
      ),
    );
  }

  Widget _buildText(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Text(
      'Reading List App',
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: 26,
        fontWeight: FontWeight.bold,
        color: colors.onSurface,
        letterSpacing: 1.5,
        shadows: [
          Shadow(
            color: colors.onSurface.withOpacity(0.45),
            offset: const Offset(1, 1),
            blurRadius: 3,
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingIndicator(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 2800),
      builder: (context, value, child) {
        return SizedBox(
          width: 150,
          child: LinearProgressIndicator(
            value: value,
            backgroundColor: colors.surface,
            color: colors.primary,
            minHeight: 5,
            borderRadius: BorderRadius.circular(10),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: colors.surface,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ScaleTransition(
              scale: _scaleAnimation,
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: _buildLogo(context),
              ),
            ),
            const SizedBox(height: 30),
            FadeTransition(opacity: _textFadeAnimation, child: _buildText(context)),
            const SizedBox(height: 80),
            _buildLoadingIndicator(context),
          ],
        ),
      ),
    );
  }
}


