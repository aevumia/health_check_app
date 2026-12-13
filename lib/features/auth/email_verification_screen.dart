
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../core/network/api_client.dart';

class EmailVerificationScreen extends StatefulWidget {
  final String email;

  const EmailVerificationScreen({
    super.key,
    required this.email,
  });

  @override
  State<EmailVerificationScreen> createState() =>
      _EmailVerificationScreenState();
}

class _EmailVerificationScreenState
    extends State<EmailVerificationScreen> {
  final tokenController = TextEditingController();

  bool isLoading = false;
  bool isResending = false;
  bool isVerified = false;

  Future<void> _verifyEmail() async {
    if (isLoading) return;

    final token = tokenController.text.trim();

    if (token.isEmpty) {
      _showMessage('Введите токен из письма');
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      await ApiClient.instance.post<dynamic>(
        '/api/v1/auth/verify-email',
        data: {
          'token': token,
        },
      );

      if (!mounted) return;

      setState(() {
        isVerified = true;
      });
    } on DioException catch (error) {
      if (!mounted) return;
      _showApiError(error);
    } catch (error) {
      if (!mounted) return;
      _showMessage('Не удалось подтвердить почту: $error');
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Future<void> _resendVerification() async {
    if (isResending) return;

    setState(() {
      isResending = true;
    });

    try {
      final response = await ApiClient.instance.post<dynamic>(
        '/api/v1/auth/resend-verification',
        data: {
          'email': widget.email,
        },
      );

      if (!mounted) return;

      String message =
          'Если аккаунт существует и почта ещё не подтверждена, '
          'письмо будет отправлено.';

      if (response.data is Map &&
          response.data['message'] is String) {
        message = response.data['message'] as String;
      }

      _showMessage(message);
    } on DioException catch (error) {
      if (!mounted) return;
      _showApiError(error);
    } catch (error) {
      if (!mounted) return;
      _showMessage('Не удалось отправить письмо: $error');
    } finally {
      if (mounted) {
        setState(() {
          isResending = false;
        });
      }
    }
  }

  void _showApiError(DioException error) {
    final statusCode = error.response?.statusCode;
    final responseData = error.response?.data;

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
          message = 'Токен недействителен, уже использован или истёк';
          break;
        case 422:
          message = 'Проверьте правильность введённых данных';
          break;
        case 429:
          message = 'Слишком много запросов. Попробуйте позже';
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Подтверждение почты'),
        automaticallyImplyLeading: !isVerified,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: isVerified
                ? _buildSuccess(colors)
                : _buildVerificationForm(colors),
          ),
        ),
      ),
    );
  }

  Widget _buildSuccess(ColorScheme colors) {
    return Column(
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
            Icons.mark_email_read_outlined,
            size: 52,
            color: colors.primary,
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'Почта подтверждена!',
          textAlign: TextAlign.center,
          style: Theme.of(context)
              .textTheme
              .headlineMedium
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),
        Text(
          'Ваш адрес ${widget.email} успешно подтверждён. '
          'Теперь вы можете войти в аккаунт.',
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
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Перейти ко входу'),
          ),
        ),
      ],
    );
  }

  Widget _buildVerificationForm(ColorScheme colors) {
    return Column(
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
              Icons.mark_email_unread_outlined,
              color: colors.primary,
              size: 42,
            ),
          ),
        ),
        const SizedBox(height: 28),
        Text(
          'Проверьте почту',
          style: Theme.of(context)
              .textTheme
              .headlineMedium
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Text(
          'Мы отправили письмо с кодом подтверждения на '
          '${widget.email}. Откройте письмо и скопируйте токен.',
          style: TextStyle(
            color: colors.onSurfaceVariant,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 28),
        TextField(
          controller: tokenController,
          keyboardType: TextInputType.text,
          autocorrect: false,
          textCapitalization: TextCapitalization.none,
          decoration: const InputDecoration(
            labelText: 'Токен из письма',
            hintText: 'Вставьте токен',
            prefixIcon: Icon(Icons.vpn_key_outlined),
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          height: 54,
          child: FilledButton(
            onPressed: isLoading ? null : _verifyEmail,
            child: isLoading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  )
                : const Text('Подтвердить почту'),
          ),
        ),
        const SizedBox(height: 12),
        Center(
          child: TextButton(
            onPressed: isResending ? null : _resendVerification,
            child: isResending
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  )
                : const Text('Отправить письмо повторно'),
          ),
        ),
      ],
    );
  }
}
