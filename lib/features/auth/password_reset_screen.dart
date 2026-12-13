
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../core/network/api_client.dart';

class PasswordResetScreen extends StatefulWidget {
  final String email;

  const PasswordResetScreen({
    super.key,
    required this.email,
  });

  @override
  State<PasswordResetScreen> createState() =>
      _PasswordResetScreenState();
}

class _PasswordResetScreenState extends State<PasswordResetScreen> {
  final tokenController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool obscurePassword = true;
  bool obscureConfirmPassword = true;
  bool isLoading = false;
  bool isSuccess = false;

  Future<void> _resetPassword() async {
    if (isLoading) return;

    final token = tokenController.text.trim();
    final password = passwordController.text;
    final confirmPassword = confirmPasswordController.text;

    if (token.isEmpty) {
      _showMessage('Введите токен из письма');
      return;
    }

    if (password.length < 8) {
      _showMessage('Пароль должен содержать минимум 8 символов');
      return;
    }

    if (password != confirmPassword) {
      _showMessage('Пароли не совпадают');
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final response = await ApiClient.instance.post<dynamic>(
        '/api/v1/auth/password-reset/confirm',
        data: {
          'token': token,
          'new_password': password,
        },
      );

      if (!mounted) return;

      final responseData = response.data;

      String message = 'Пароль успешно изменён';

      if (responseData is Map &&
          responseData['message'] is String) {
        message = responseData['message'] as String;
      }

      setState(() {
        isSuccess = true;
      });

      _showMessage(message);
    } on DioException catch (error) {
      if (!mounted) return;

      _showApiError(error);
    } catch (error) {
      if (!mounted) return;

      _showMessage('Не удалось изменить пароль: $error');
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  void _showApiError(DioException error) {
    final responseData = error.response?.data;
    final statusCode = error.response?.statusCode;

    String message;

    if (responseData is Map &&
        responseData['detail'] != null) {
      final detail = responseData['detail'];

      message = detail is String
          ? detail
          : 'Проверьте введённые данные';
    } else {
      switch (statusCode) {
        case 400:
          message = 'Токен недействителен или срок его действия истёк';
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

  @override
  void dispose() {
    tokenController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    if (isSuccess) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Восстановление пароля'),
        ),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: Icon(
                      Icons.check_circle_outline,
                      size: 52,
                      color: colors.primary,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Пароль изменён!',
                    textAlign: TextAlign.center,
                    style: Theme.of(context)
                        .textTheme
                        .headlineMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Теперь вы можете войти в Health Check '
                    'с новым паролем.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: FilledButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Вернуться ко входу'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Новый пароль'),
      ),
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
                      Icons.lock_reset,
                      color: colors.primary,
                      size: 42,
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                Text(
                  'Установите новый пароль',
                  style: Theme.of(context)
                      .textTheme
                      .headlineMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                Text(
                  'Мы отправили токен для восстановления на '
                  '${widget.email}. Найдите письмо от Health Check '
                  'и вставьте токен ниже.',
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 28),
                TextField(
                  controller: tokenController,
                  keyboardType: TextInputType.text,
                  textCapitalization: TextCapitalization.none,
                  autocorrect: false,
                  decoration: const InputDecoration(
                    labelText: 'Токен из письма',
                    hintText: 'Вставьте токен',
                    prefixIcon: Icon(Icons.vpn_key_outlined),
                  ),
                ),
                const SizedBox(height: 18),
                TextField(
                  controller: passwordController,
                  obscureText: obscurePassword,
                  decoration: InputDecoration(
                    labelText: 'Новый пароль',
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
                const SizedBox(height: 18),
                TextField(
                  controller: confirmPasswordController,
                  obscureText: obscureConfirmPassword,
                  onSubmitted: (_) => _resetPassword(),
                  decoration: InputDecoration(
                    labelText: 'Повторите новый пароль',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          obscureConfirmPassword =
                              !obscureConfirmPassword;
                        });
                      },
                      icon: Icon(
                        obscureConfirmPassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: FilledButton(
                    onPressed: isLoading ? null : _resetPassword,
                    child: isLoading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                        : const Text('Изменить пароль'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
