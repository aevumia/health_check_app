
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../core/models/app_user.dart';
import '../../core/network/api_client.dart';
import '../../core/storage/token_storage.dart';
import '../../core/auth/auth_flow.dart';

import 'password_reset_screen.dart';
import 'email_verification_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool isLogin = true;
  bool obscurePassword = true;
  bool isLoading = false;
  bool isResetLoading = false;

  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final nameController = TextEditingController();

  // ============================================================
  // АВТОРИЗАЦИЯ И РЕГИСТРАЦИЯ
  // ============================================================

  Future<void> _continue() async {
    if (isLoading) return;

    final email = emailController.text.trim();
    final password = passwordController.text;
    final name = nameController.text.trim();

    if (email.isEmpty || !email.contains('@')) {
      _showMessage('Введите корректный адрес электронной почты');
      return;
    }

    if (password.length < 8) {
      _showMessage('Пароль должен содержать минимум 8 символов');
      return;
    }

    if (!isLogin && name.isEmpty) {
      _showMessage('Введите ваше имя');
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final endpoint = isLogin
    ? '/auth/login'
    : '/auth/register';

      final response = await ApiClient.instance.post<dynamic>(
        endpoint,
        data: {
          'email': email,
          'password': password,
        },
      );

      final responseData = Map<String, dynamic>.from(
        response.data as Map,
      );

      final token = responseData['access_token'] as String?;

      if (token == null || token.isEmpty) {
        throw Exception('Сервер не вернул токен авторизации');
      }

      // ========================================================
      // ПОДТВЕРЖДЕНИЕ EMAIL ПОСЛЕ РЕГИСТРАЦИИ
      // ========================================================

      if (!isLogin) {
        final userData = responseData['user'];

        final emailVerified = userData is Map
            ? userData['email_verified'] == true
            : false;

        if (!emailVerified) {
          if (!mounted) return;

          final verified = await Navigator.push<bool>(
            context,
            MaterialPageRoute(
              builder: (_) => EmailVerificationScreen(
                email: email,
              ),
            ),
          );

          if (!mounted) return;

          if (verified == true) {
            setState(() {
              isLogin = true;
              emailController.text = email;
              passwordController.clear();
            });

            _showMessage('Теперь войдите с вашим паролем');
          }

          return;
        }
      }

      // ========================================================
      // СОХРАНЕНИЕ ТОКЕНА
      // ========================================================

      await TokenStorage.instance.saveToken(token);

      final userData = AppUserData.instance;

      if (!isLogin) {
        userData.user = AppUser(
          fullName: name,
          email: email,
        );
      } else {
        userData.user.email = email;
      }

      userData.isAuthenticated = true;

      final destination = await AuthFlow.resolveDestination();

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => destination,
        ),
        (route) => false,
      );
    } on DioException catch (error) {
      if (!mounted) return;
      _showApiError(error);
    } catch (error) {
      if (!mounted) return;
      _showMessage('Не удалось выполнить авторизацию: $error');
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // ============================================================
  // ВОССТАНОВЛЕНИЕ ПАРОЛЯ
  // ============================================================

  Future<void> _requestPasswordReset(String email) async {
    if (isResetLoading) return;

    if (email.isEmpty || !email.contains('@')) {
      _showMessage('Введите корректный адрес электронной почты');
      return;
    }

    setState(() {
      isResetLoading = true;
    });

    try {
      await ApiClient.instance.post<dynamic>(
        '/auth/password-reset/request',
        data: {
          'email': email,
        },
      );

      if (!mounted) return;

      _showMessage(
        'Если аккаунт существует, инструкция отправлена на почту.',
      );

      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PasswordResetScreen(
            email: email,
          ),
        ),
      );
    } on DioException catch (error) {
      if (!mounted) return;
      _showApiError(error);
    } catch (error) {
      if (!mounted) return;
      _showMessage('Не удалось отправить запрос: $error');
    } finally {
      if (mounted) {
        setState(() {
          isResetLoading = false;
        });
      }
    }
  }

  void _showPasswordResetDialog() {
    final resetEmailController = TextEditingController(
      text: emailController.text.trim(),
    );

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Восстановление пароля'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Введите электронную почту, указанную при регистрации. '
                'Мы отправим инструкцию по восстановлению пароля.',
              ),
              const SizedBox(height: 20),
              TextField(
                controller: resetEmailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Электронная почта',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: isResetLoading
                  ? null
                  : () => Navigator.pop(dialogContext),
              child: const Text('Отмена'),
            ),
            FilledButton(
              onPressed: isResetLoading
                  ? null
                  : () async {
                      final email = resetEmailController.text.trim();

                      if (email.isEmpty || !email.contains('@')) {
                        _showMessage('Введите корректный email');
                        return;
                      }

                      Navigator.pop(dialogContext);

                      emailController.text = email;

                      await _requestPasswordReset(email);
                    },
              child: const Text('Отправить'),
            ),
          ],
        );
      },
    ).then((_) {
      resetEmailController.dispose();
    });
  }

  // ============================================================
  // ПОДТВЕРЖДЕНИЕ EMAIL
  // ============================================================

  Future<void> _openEmailVerification() async {
    final email = emailController.text.trim();

    if (email.isEmpty || !email.contains('@')) {
      _showMessage('Сначала введите адрес электронной почты');
      return;
    }

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EmailVerificationScreen(
          email: email,
        ),
      ),
    );
  }

  // ============================================================
  // ОБРАБОТКА ОШИБОК API
  // ============================================================

  void _showApiError(DioException error) {
    final statusCode = error.response?.statusCode;
    final responseData = error.response?.data;

    String message;

    if (responseData is Map && responseData['detail'] != null) {
      final detail = responseData['detail'];

      if (detail is String) {
        message = detail;
      } else {
        message = 'Проверьте правильность введённых данных';
      }
    } else {
      switch (statusCode) {
        case 400:
          message = 'Запрос некорректен. Проверьте введённые данные';
          break;
        case 401:
          message = 'Неверная почта или пароль';
          break;
        case 403:
          message = 'Доступ запрещён. Возможно, почта не подтверждена';
          break;
        case 409:
          message = 'Пользователь с такой почтой уже существует';
          break;
        case 422:
          message = 'Проверьте правильность введённых данных';
          break;
        case 429:
          message = 'Слишком много попыток. Попробуйте позже';
          break;
        default:
          if (error.type == DioExceptionType.connectionTimeout ||
              error.type == DioExceptionType.receiveTimeout ||
              error.type == DioExceptionType.connectionError) {
            message = 'Нет соединения с сервером';
          } else {
            message = 'Ошибка сервера. Попробуйте позже';
          }
      }
    }

    _showMessage(message);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ============================================================
  // ОСВОБОЖДЕНИЕ РЕСУРСОВ
  // ============================================================

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    nameController.dispose();
    super.dispose();
  }

  // ============================================================
  // ИНТЕРФЕЙС
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Icon(
                      Icons.favorite_outline,
                      color: colors.primary,
                      size: 42,
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                Text(
                  isLogin ? 'С возвращением!' : 'Создайте аккаунт',
                  style: Theme.of(context)
                      .textTheme
                      .headlineMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),

                const SizedBox(height: 8),

                Text(
                  isLogin
                      ? 'Войдите, чтобы продолжить заботиться о здоровье'
                      : 'Зарегистрируйтесь, чтобы создать свой медицинский паспорт',
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 30),

                if (!isLogin) ...[
                  _field(
                    controller: nameController,
                    label: 'Ваше имя',
                    hint: 'Например, Анна Иванова',
                    icon: Icons.person_outline,
                  ),
                  const SizedBox(height: 16),
                ],

                _field(
                  controller: emailController,
                  label: 'Электронная почта',
                  hint: 'example@mail.com',
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                ),

                const SizedBox(height: 16),

                TextField(
                  controller: passwordController,
                  obscureText: obscurePassword,
                  decoration: InputDecoration(
                    labelText: 'Пароль',
                    hintText: 'Минимум 8 символов',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          obscurePassword = !obscurePassword;
                        });
                      },
                      icon: Icon(
                        obscurePassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                    ),
                  ),
                ),

                if (isLogin) ...[
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: isLoading || isResetLoading
                          ? null
                          : _showPasswordResetDialog,
                      child: const Text('Забыли пароль?'),
                    ),
                  ),

                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: isLoading || isResetLoading
                          ? null
                          : _openEmailVerification,
                      child: const Text('Подтвердить почту'),
                    ),
                  ),
                ],

                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: FilledButton(
                    onPressed: isLoading ? null : _continue,
                    child: isLoading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            isLogin
                                ? 'Войти'
                                : 'Зарегистрироваться',
                          ),
                  ),
                ),

                const SizedBox(height: 20),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      isLogin
                          ? 'Нет аккаунта? '
                          : 'Уже есть аккаунт? ',
                    ),
                    TextButton(
                      onPressed: isLoading
                          ? null
                          : () {
                              setState(() {
                                isLogin = !isLogin;
                              });
                            },
                      child: Text(
                        isLogin ? 'Регистрация' : 'Войти',
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                Center(
                  child: Text(
                    'Продолжая, вы соглашаетесь с условиями использования '
                    'и политикой конфиденциальности.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
      ),
    );
  }
}
