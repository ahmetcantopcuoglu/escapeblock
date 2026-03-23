import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/level_data.dart';
import '../models/block_model.dart';
import '../core/engine/game_engine.dart';
import '../core/constants/colors.dart';
import '../widgets/board_widget.dart';
import '../widgets/powerup_toolbar.dart'; // YENİ
import 'package:shared_preferences/shared_preferences.dart';

class GameScreen extends StatefulWidget {
  final String levelFile;
  final int currentLevel;
  const GameScreen({super.key, required this.levelFile, required this.currentLevel});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  LevelData? levelData;
  late GameEngine engine;
  final double cellSize = 42.0;
  bool isHammerLocked = true; // Balyoz kilitli başlar

  @override
  void initState() {
    super.initState();
    _loadLevel();
  }

  Future<void> _loadLevel() async {
    final String response = await rootBundle.loadString(widget.levelFile);
    final Map<String, dynamic> data = json.decode(response) as Map<String, dynamic>;
    setState(() {
      levelData = LevelData.fromJson(data);
      engine = GameEngine(
        levelData!,
        onBlockEscaped: (BlockModel block) async {
          await Future.delayed(const Duration(milliseconds: 200));
          setState(() { levelData!.blocks.removeWhere((b) => b.id == block.id); });
          _checkWin();
        },
        onWrongPortal: () {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Yanlış Portal!'), backgroundColor: Colors.redAccent, duration: Duration(milliseconds: 500)));
        },
      );
    });
  }
void _checkWin() async {
    if (levelData!.blocks.every((b) => b.type.startsWith('gray') || b.type.startsWith('void'))) {
      
      // Başarıyla geçilen bölümü hafızaya kaydet
      final prefs = await SharedPreferences.getInstance();
      int lastPassed = prefs.getInt('blockWarp_lastPassed') ?? 0;
      if (widget.currentLevel > lastPassed) {
        await prefs.setInt('blockWarp_lastPassed', widget.currentLevel);
      }
      
      if (!mounted) return; // Güvenlik kontrolü: Ekran hala açık mı?

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext dialogContext) => AlertDialog(
          backgroundColor: AppColors.boardBackground,
          title: const Text('Bölüm Tamamlandı! 🎉', style: TextStyle(color: Colors.greenAccent)),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext); // Dialogu kapat
                
                if (levelData!.nextLevel != null) {
                  // İŞTE DÜZELTİLEN KISIM BURASI: currentLevel bilgisini gönderiyoruz
                  Navigator.pushReplacement(
                    context, 
                    MaterialPageRoute(
                      builder: (context) => GameScreen(
                        levelFile: 'assets/levels/${levelData!.nextLevel}',
                        currentLevel: widget.currentLevel + 1, 
                      )
                    )
                  );
                } else {
                  Navigator.pop(context); // Menüye dön
                }
              },
              child: const Text('Sonraki Bölüm ➔', style: TextStyle(color: Colors.white, fontSize: 18)),
            )
          ],
        ),
      );
    }
  }

  // YENİ: Reklam İzleme Simülasyonu
  void _watchAd() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.black,
        title: const Text('Reklam İzleniyor...', style: TextStyle(color: Colors.white)),
        content: const LinearProgressIndicator(color: Colors.red),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              setState(() { isHammerLocked = false; });
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Balyozun Kilidi Açıldı!'), backgroundColor: Colors.green));
            },
            child: const Text('Geç', style: TextStyle(color: Colors.white)),
          )
        ],
      ),
    );
  }

  // YENİ: Bloğu 90 Derece Döndürme Mantığı
  void _rotateBlock(BlockModel block, int angle) {
    if (block.type.startsWith('gray') || block.type.startsWith('void')) return;

    List<List<int>> newCells = [];
    for (var cell in block.cells) {
      int r = cell[0], c = cell[1];
      if (angle == 90) newCells.add([c, -r]);
      else if (angle == -90) newCells.add([-c, r]);
    }

    // Matrisi 0,0 noktasına yasla
    int minR = newCells.map((e) => e[0]).reduce((a, b) => a < b ? a : b);
    int minC = newCells.map((e) => e[1]).reduce((a, b) => a < b ? a : b);
    List<List<int>> shiftedCells = newCells.map((e) => [e[0] - minR, e[1] - minC]).toList();

    // Duvara veya başka bloğa çarpıyor mu diye kontrol et
    bool canRotate = true;
    for (var cell in shiftedCells) {
      int r = block.r + cell[0]; int c = block.c + cell[1];
      if (r < 0 || r >= levelData!.rows || c < 0 || c >= levelData!.cols) { canRotate = false; break; }
      for (var other in levelData!.blocks) {
        if (other.id == block.id) continue;
        for (var oCell in other.cells) { if (other.r + oCell[0] == r && other.c + oCell[1] == c) { canRotate = false; break; } }
      }
    }

    if (canRotate) {
      setState(() { block.cells = shiftedCells; });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Alan yetersiz! Döndürülemiyor.'), backgroundColor: Colors.orange));
    }
  }

  // YENİ: Gri Bloğu Kırma Mantığı
  void _breakBlock(BlockModel block) {
    if (block.type.startsWith('gray')) {
      setState(() {
        levelData!.blocks.removeWhere((b) => b.id == block.id);
        isHammerLocked = true; // Balyoz kullanıldı, geri kilitle
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Sadece gri engeller kırılabilir!'), backgroundColor: Colors.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (levelData == null) return const Scaffold(body: Center(child: CircularProgressIndicator(color: Colors.blueAccent)));

    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0, title: const Text('BlockWarp'), centerTitle: true),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: BoardWidget(
                levelData: levelData!,
                cellSize: cellSize,
                onMoveAttempt: (block, dR, dC) { setState(() { engine.attemptMove(block, dR, dC); }); },
                onRotateAttempt: _rotateBlock,
                onBreakAttempt: _breakBlock,
              ),
            ),
          ),
          PowerupToolbar(isHammerLocked: isHammerLocked, onWatchAd: _watchAd),
          const SizedBox(height: 30),
        ],
      ),
    );
  }
}