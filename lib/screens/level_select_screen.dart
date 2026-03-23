import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/colors.dart';
import 'game_screen.dart';

class LevelSelectScreen extends StatefulWidget {
  const LevelSelectScreen({super.key});

  @override
  State<LevelSelectScreen> createState() => _LevelSelectScreenState();
}

class _LevelSelectScreenState extends State<LevelSelectScreen> {
  final int totalLevels = 14; // Toplam bölüm sayısı
  int lastPassedLevel = 0;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  // Cihazın hafızasından geçilen son bölümü oku
  Future<void> _loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      lastPassedLevel = prefs.getInt('blockWarp_lastPassed') ?? 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context), // Geri butonu
        ),
        title: const Text('Bölüm Seçimi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24)),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3, // Yan yana 3 kutu
            crossAxisSpacing: 15,
            mainAxisSpacing: 15,
          ),
          itemCount: totalLevels,
          itemBuilder: (context, index) {
            int level = index + 1;
            bool isPassed = level <= lastPassedLevel;
            bool isUnlocked = level == lastPassedLevel + 1;
            bool isLocked = level > lastPassedLevel + 1;

            Color bgColor; Color borderColor; Color textColor; IconData? icon;

            // Kutu Tasarımları (HTML'deki CSS'lerin Flutter karşılığı)
            if (isPassed) {
              bgColor = Colors.green.withOpacity(0.05);
              borderColor = Colors.green.withOpacity(0.5);
              textColor = Colors.greenAccent;
              icon = Icons.check;
            } else if (isUnlocked) {
              bgColor = Colors.blue.withOpacity(0.05);
              borderColor = Colors.blue;
              textColor = Colors.blueAccent;
              icon = null;
            } else {
              bgColor = Colors.white.withOpacity(0.03);
              borderColor = Colors.yellow.withOpacity(0.2);
              textColor = Colors.grey;
              icon = Icons.lock;
            }

            return GestureDetector(
              onTap: () {
                if (isLocked) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Bu bölüm henüz kilitli!'), backgroundColor: Colors.orange));
                } else {
                  // 1'i "01", 2'yi "02" formatına çevir
                  String levelStr = level.toString().padLeft(2, '0');
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => GameScreen(levelFile: 'assets/levels/level_$levelStr.json', currentLevel: level),
                    ),
                  ).then((_) => _loadProgress()); // Oyundan dönünce kilitleri güncelle
                }
              },
              child: Container(
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: borderColor, width: 2),
                  boxShadow: isUnlocked ? [BoxShadow(color: Colors.blue.withOpacity(0.3), blurRadius: 15)] : [],
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Text(level.toString(), style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: textColor)),
                    if (icon != null)
                      Positioned(bottom: 8, child: Icon(icon, color: textColor, size: 20)),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}