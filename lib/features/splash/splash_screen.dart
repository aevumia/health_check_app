
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/auth/auth_flow.dart';
import '../../core/constants/app_colors.dart';
import '../../core/storage/token_storage.dart';
import '../auth/auth_screen.dart';
import '../auth/onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  static const String _onboardingKey = 'onboarding_completed';

  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _scaleAnimation = Tween<double>(
      begin: 0.65,
      end: 1,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutBack,
      ),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeIn,
    );

    _controller.forward();
    unawaited(_openNextScreen());
  }

  Future<void> _openNextScreen() async {
    await Future.delayed(const Duration(milliseconds: 1800));

    if (!mounted) return;

    Widget destination;

    try {
      final hasToken = await TokenStorage.instance.hasToken();

      if (hasToken) {
        // Восстанавливаем серверную сессию.
        destination = await AuthFlow.resolveDestination();
      } else {
        final preferences = await SharedPreferences.getInstance();
        final onboardingCompleted =
            preferences.getBool(_onboardingKey) ?? false;

        destination = onboardingCompleted
            ? const AuthScreen()
            : const OnboardingScreen();
      }
    } catch (error) {
      // При временной недоступности сервера не удаляем JWT.
      destination = const AuthScreen();
    }

    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => destination,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final background = isDark
        ? AppColors.darkBackground
        : AppColors.lightBackground;

    final primary = isDark
        ? AppColors.darkPrimary
        : AppColors.primary;

    final textColor = isDark
        ? AppColors.darkText
        : AppColors.lightText;

    final secondary = isDark
        ? AppColors.darkSecondary
        : AppColors.lightSecondary;

    return Scaffold(
      backgroundColor: background,
      body: Center(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return FadeTransition(
              opacity: _fadeAnimation,
              child: ScaleTransition(
                scale: _scaleAnimation,
                child: child,
              ),
            );
          },
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 104,
                height: 104,
                decoration: BoxDecoration(
                  color: primary,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Icon(
                  Icons.monitor_heart_rounded,
                  size: 58,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 25),
              Text(
                'Чек-ап здоровья',
                style: TextStyle(
                  color: textColor,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.8,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Здоровье под контролем',
                style: TextStyle(
                  color: secondary,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 55),
              SizedBox(
                width: 30,
                height: 30,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
