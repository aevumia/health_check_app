
import 'dart:async';

import 'package:flutter/material.dart';

import 'core/settings/app_settings.dart';
import 'core/theme/app_theme.dart';
import 'features/splash/splash_screen.dart';

class HealthCheckApp extends StatefulWidget {
  const HealthCheckApp({super.key});

  @override
  State<HealthCheckApp> createState() => _HealthCheckAppState();
}

class _HealthCheckAppState extends State<HealthCheckApp> {
  @override
  void initState() {
    super.initState();

    // Загружаем настройки приложения.
    unawaited(AppSettings.instance.load());
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppSettings.instance,
      builder: (context, child) {
        return MaterialApp(
          title: 'Health Check',
          debugShowCheckedModeBanner: false,

          // Светлая тема.
          theme: AppTheme.lightTheme,

          // Тёмная тема.
          darkTheme: AppTheme.darkTheme,

          // Автоматическое переключение темы.
          themeMode: AppSettings.instance.themeMode,

          // Стартовый экран приложения.
          home: const SplashScreen(),
        );
      },
    );
  }
}
