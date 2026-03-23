import 'package:flutter/material.dart';
import 'screens/main_menu_screen.dart';
import 'core/constants/colors.dart';

void main() {
  runApp(const BlockWarpApp());
}

class BlockWarpApp extends StatelessWidget {
  const BlockWarpApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BlockWarp',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.background,
        fontFamily: 'Segoe UI',
      ),
      home: const MainMenuScreen(),
    );
  }
}