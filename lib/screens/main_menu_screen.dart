import 'package:flutter/material.dart';
import '../core/constants/colors.dart';
import 'game_screen.dart';
import 'level_select_screen.dart';

class MainMenuScreen extends StatelessWidget {
  const MainMenuScreen({super.key});

  void _showHowToPlay(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AppColors.boardBackground,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Colors.blue, width: 2),
          ),
          title: const Text(
            'Nasıl Oynanır?',
            style: TextStyle(color: Colors.blue),
          ),
          content: const Text(
            'Amacınız renkli blokları kaydırarak kendi rengindeki portallara sokmaktır.\n\n'
            '• Blokları parmağınızla kaydırın.\n'
            '• Gri bloklar engellerdir.\n'
            '• Boş (siyah) blokları boya havuzlarına sokarak renklendirin!',
            style: TextStyle(color: Colors.white70, height: 1.5),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'KAPAT',
                style: TextStyle(
                  color: Colors.redAccent,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.8),
            radius: 1.5,
            colors: [Color(0xFF2A2A40), AppColors.background],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'BlockWarp',
              style: TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 4,
                shadows: [Shadow(color: Colors.blueAccent, blurRadius: 20)],
              ),
            ),
            const SizedBox(height: 60),
            _buildMenuButton('BAŞLAT', Colors.green, () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const LevelSelectScreen(),
                ),
              );
            }),
            const SizedBox(height: 20),
            _buildMenuButton('AYARLAR', Colors.transparent, () {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('Ayarlar Yakında!')));
            }, isSub: true),
            const SizedBox(height: 20),
            _buildMenuButton(
              'NASIL OYNANIR?',
              Colors.transparent,
              () => _showHowToPlay(context),
              isSub: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuButton(
    String text,
    Color color,
    VoidCallback onTap, {
    bool isSub = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 250,
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          color: isSub ? Colors.white.withOpacity(0.05) : color,
          borderRadius: BorderRadius.circular(50),
          border: isSub
              ? Border.all(color: Colors.blue.withOpacity(0.3), width: 2)
              : null,
          boxShadow: isSub
              ? []
              : [
                  BoxShadow(
                    color: color.withOpacity(0.5),
                    blurRadius: 20,
                    offset: const Offset(0, 5),
                  ),
                ],
        ),
        child: Center(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
