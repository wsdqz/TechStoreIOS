// вход по PIN

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../services/storage_service.dart';
import '../widgets/glass_card.dart';
import 'home_screen.dart';
import '../widgets/glass_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  // создаёт состояние экрана
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _pinController = TextEditingController();
  String? _error;

  // освобождает контроллер поля
  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  // сверяет PIN и пускает внутрь
  Future<void> _login() async {
    final pin = await context.read<StorageService>().readPin();
    if (!mounted) return;

    if (_pinController.text != pin) {
      setState(() => _error = 'Wrong PIN');
      return;
    }
    Navigator.pushReplacement(
      context,
      CupertinoPageRoute(builder: (_) => const HomeScreen()),
    );
  }

  // стеклянная карточка с полем PIN
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Container(
        // мягкий фон нужен, чтобы стекло было видно
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              theme.colorScheme.primary.withValues(alpha: 0.35),
              theme.scaffoldBackgroundColor,
            ],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: GlassCard(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    CupertinoIcons.lock,
                    size: 48,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Tech Store Admin',
                    style: theme.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),
                  CupertinoTextField(
                    controller: _pinController,
                    placeholder: 'PIN',
                    obscureText: true,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: theme.cardTheme.color,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    style: theme.textTheme.titleMedium,
                    onSubmitted: (_) => _login(),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      _error!,
                      style: const TextStyle(color: CupertinoColors.systemRed),
                    ),
                  ],
                  const SizedBox(height: 16),
                  GlassButton(label: 'Sign in', onPressed: _login),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
