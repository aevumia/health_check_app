
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettings extends ChangeNotifier {
  AppSettings._();

  static final AppSettings instance = AppSettings._();

  static const String _themeKey = 'app_theme_mode';
  static const String _notificationsKey = 'notifications_enabled';
  static const String _examinationsKey = 'examination_notifications';
  static const String _vaccinationsKey = 'vaccination_notifications';
  static const String _appointmentsKey = 'appointment_notifications';

  ThemeMode _themeMode = ThemeMode.system;

  bool _notificationsEnabled = true;
  bool _examinationNotifications = true;
  bool _vaccinationNotifications = true;
  bool _appointmentNotifications = true;

  ThemeMode get themeMode => _themeMode;

  bool get notificationsEnabled => _notificationsEnabled;
  bool get examinationNotifications => _examinationNotifications;
  bool get vaccinationNotifications => _vaccinationNotifications;
  bool get appointmentNotifications => _appointmentNotifications;

  Future<void> load() async {
    final preferences = await SharedPreferences.getInstance();

    final savedTheme = preferences.getString(_themeKey);

    switch (savedTheme) {
      case 'light':
        _themeMode = ThemeMode.light;
        break;
      case 'dark':
        _themeMode = ThemeMode.dark;
        break;
      default:
        _themeMode = ThemeMode.system;
    }

    _notificationsEnabled =
        preferences.getBool(_notificationsKey) ?? true;

    _examinationNotifications =
        preferences.getBool(_examinationsKey) ?? true;

    _vaccinationNotifications =
        preferences.getBool(_vaccinationsKey) ?? true;

    _appointmentNotifications =
        preferences.getBool(_appointmentsKey) ?? true;

    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();

    final preferences = await SharedPreferences.getInstance();

    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };

    await preferences.setString(_themeKey, value);
  }

  Future<void> setNotificationsEnabled(bool value) async {
    _notificationsEnabled = value;

    if (!value) {
      _examinationNotifications = false;
      _vaccinationNotifications = false;
      _appointmentNotifications = false;
    }

    notifyListeners();

    final preferences = await SharedPreferences.getInstance();

    await preferences.setBool(_notificationsKey, value);
    await preferences.setBool(_examinationsKey, _examinationNotifications);
    await preferences.setBool(_vaccinationsKey, _vaccinationNotifications);
    await preferences.setBool(_appointmentsKey, _appointmentNotifications);
  }

  Future<void> setExaminationNotifications(bool value) async {
    _examinationNotifications = value;
    notifyListeners();

    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_examinationsKey, value);
  }

  Future<void> setVaccinationNotifications(bool value) async {
    _vaccinationNotifications = value;
    notifyListeners();

    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_vaccinationsKey, value);
  }

  Future<void> setAppointmentNotifications(bool value) async {
    _appointmentNotifications = value;
    notifyListeners();

    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_appointmentsKey, value);
  }
}
