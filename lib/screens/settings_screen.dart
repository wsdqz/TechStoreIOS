// настройки: тема, PIN, ссылка и выход

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../providers/theme_cubit.dart';
import '../services/storage_service.dart';
import '../widgets/deep_link.dart';
import '../widgets/show_message.dart';
import 'login_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  // создаёт состояние экрана
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _pinController = TextEditingController();
  final _linkController = TextEditingController();

  // подставляет ссылку из буфера
  @override
  void initState() {
    super.initState();
    _pasteLink();
  }

  // если в буфере наша ссылка, вставляет её в поле
  Future<void> _pasteLink() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim() ?? '';
    if (mounted && text.startsWith('narxoz://')) _linkController.text = text;
  }

  // открывает ссылку из поля
  void _openTypedLink() {
    FocusScope.of(context).unfocus();
    final uri = Uri.tryParse(_linkController.text.trim());
    if (uri == null || !openDeepLink(context, uri)) {
      showMessage(context, 'Wrong link');
    }
  }

  // освобождает контроллеры полей
  @override
  void dispose() {
    _pinController.dispose();
    _linkController.dispose();
    super.dispose();
  }

  // проверяет длину и меняет PIN
  Future<void> _savePin() async {
    final pin = _pinController.text.trim();
    if (pin.length < 4) {
      showMessage(context, 'PIN needs 4 digits or more');
      return;
    }
    await context.read<StorageService>().savePin(pin);
    if (!mounted) return;
    _pinController.clear();
    showMessage(context, 'PIN changed');
  }

  // рисует экран
  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeCubit>().state;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          CupertinoSliverNavigationBar(
            largeTitle: const Text('Settings'),
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            border: null,
          ),
          SliverPadding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).padding.bottom + 16,
            ),
            sliver: SliverList.list(
              children: [
                CupertinoListSection.insetGrouped(
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardTheme.color,
                    borderRadius: BorderRadius.circular(26),
                  ),
                  backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                  children: [
                    CupertinoListTile(
                      title: const Text('Dark theme'),
                      trailing: CupertinoSwitch(
                        value: isDark,
                        onChanged: (value) =>
                            context.read<ThemeCubit>().setDark(value),
                      ),
                    ),
                  ],
                ),
                CupertinoListSection.insetGrouped(
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardTheme.color,
                    borderRadius: BorderRadius.circular(26),
                  ),
                  backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                  header: const Text('New PIN (stored encrypted)'),
                  children: [
                    CupertinoTextField.borderless(
                      controller: _pinController,
                      placeholder: '4 digits or more',
                      obscureText: true,
                      keyboardType: TextInputType.number,
                      padding: const EdgeInsets.all(16),
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    CupertinoListTile(
                      title: Text(
                        'Change PIN',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      onTap: _savePin,
                    ),
                  ],
                ),
                CupertinoListSection.insetGrouped(
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardTheme.color,
                    borderRadius: BorderRadius.circular(26),
                  ),
                  backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                  header: const Text('Deep link'),
                  children: [
                    CupertinoTextField.borderless(
                      controller: _linkController,
                      placeholder: 'narxoz://store/product/p78',
                      padding: const EdgeInsets.all(16),
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    CupertinoListTile(
                      title: Text(
                        'Open link',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      onTap: _openTypedLink,
                    ),
                  ],
                ),
                CupertinoListSection.insetGrouped(
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardTheme.color,
                    borderRadius: BorderRadius.circular(26),
                  ),
                  backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                  children: [
                    CupertinoListTile(
                      title: const Text(
                        'Log out',
                        style: TextStyle(color: CupertinoColors.systemRed),
                      ),
                      onTap: () => Navigator.pushReplacement(
                        context,
                        CupertinoPageRoute(builder: (_) => const LoginScreen()),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
