// запуск админки: кубиты и темы

import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'providers/orders_cubit.dart';
import 'providers/products_cubit.dart';
import 'providers/theme_cubit.dart';
import 'screens/login_screen.dart';
import 'services/storage_service.dart';

// читает диск, создаёт кубиты и запускает приложение
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // читаем диск ДО runApp, чтобы тема была готова с первого кадра
  final storage = await StorageService.create();

  runApp(
    RepositoryProvider.value(
      value: storage,
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => ThemeCubit(storage)),
          BlocProvider(create: (_) => OrdersCubit(storage)..load()),
          BlocProvider(create: (_) => ProductsCubit(storage)..load()),
        ],
        child: const AdminApp(),
      ),
    ),
  );
}

class AdminApp extends StatelessWidget {
  const AdminApp({super.key});

  // тема в стиле Apple: синий акцент и белые карточки
  ThemeData _theme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final blue = isDark ? const Color(0xFF2997FF) : const Color(0xFF0066CC);
    final canvas = isDark ? Colors.black : const Color(0xFFF5F5F7);
    final card = isDark ? const Color(0xFF272729) : Colors.white;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: ColorScheme.fromSeed(
        seedColor: blue,
        brightness: brightness,
      ).copyWith(primary: blue, onPrimary: Colors.white, surface: canvas),
      scaffoldBackgroundColor: canvas,
      cardTheme: CardThemeData(
        color: card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
      ),
    );
  }

  // включает нужную тему и открывает вход по PIN
  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeCubit>().state;

    return MaterialApp(
      title: 'Tech Store Admin',
      debugShowCheckedModeBanner: false,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      scrollBehavior: const MaterialScrollBehavior().copyWith(
        dragDevices: PointerDeviceKind.values.toSet(),
      ),
      home: const LoginScreen(),
    );
  }
}
