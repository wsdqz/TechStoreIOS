// главный экран с тремя вкладками

import 'package:cupertino_native_better/cupertino_native_better.dart';

import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../widgets/deep_link.dart';
import '../providers/orders_cubit.dart';
import 'dashboard_screen.dart';
import 'inventory_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  // создаёт состояние экрана
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;
  StreamSubscription<Uri>? _linkSubscription;

  // начинает слушать deep link
  @override
  void initState() {
    super.initState();
    // Deep link: narxoz://store/product/p123 (открывается после входа по PIN)
    _linkSubscription = AppLinks().uriLinkStream.listen(_openLink);
  }

  // открывает экран по пришедшей ссылке
  void _openLink(Uri uri) => openDeepLink(context, uri);

  // перестаёт слушать ссылки
  @override
  void dispose() {
    _linkSubscription?.cancel();
    super.dispose();
  }

  // рисует вкладку и стеклянную панель с бейджем
  @override
  Widget build(BuildContext context) {
    final newCount = context.watch<OrdersCubit>().state.newCount;
    const screens = [DashboardScreen(), InventoryScreen(), SettingsScreen()];

    return Scaffold(
      // клавиатура ложится поверх экрана, поэтому Column не переполняется
      resizeToAvoidBottomInset: false,
      // контент заезжает под стеклянную панель, поэтому размытие заметно
      extendBody: true,
      body: screens[_tab],
      // нативная панель iOS: сама плавает над контентом и даёт стекло
      bottomNavigationBar: CNTabBar(
        currentIndex: _tab,
        onTap: (i) => setState(() => _tab = i),
        tint: Theme.of(context).colorScheme.primary,
        iconSize: 20,
        items: [
          CNTabBarItem(
            label: 'Orders',
            icon: const CNSymbol('doc.text', size: 20),
            badge: newCount > 0 ? '$newCount' : null,
          ),
          const CNTabBarItem(
            label: 'Inventory',
            icon: CNSymbol('shippingbox', size: 20),
          ),
          const CNTabBarItem(
            label: 'Settings',
            icon: CNSymbol('gearshape', size: 20),
          ),
        ],
      ),
    );
  }
}
