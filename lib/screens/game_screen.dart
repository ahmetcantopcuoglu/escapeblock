import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/level_data.dart';
import '../models/block_model.dart';
import '../core/engine/game_engine.dart';
import '../core/constants/colors.dart';
import '../widgets/board_widget.dart';
import '../widgets/powerup_toolbar.dart';

class GameScreen extends StatefulWidget {
  final String levelFile;
  final int currentLevel;

  const GameScreen({
    super.key,
    required this.levelFile,
    required this.currentLevel,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  LevelData? levelData;
  late GameEngine engine;
  final double cellSize = 42.0;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    _loadLevel();
    
    // Seviye 11 için özel bilgilendirme
    if (widget.currentLevel == 11) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _showLevel11Info());
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  // --- SEVİYE 11 PORTAL BİLGİSİ ---
  void _showLevel11Info() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.grey[900],
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Colors.cyanAccent, width: 2),
        ),
        title: const Row(
          children: [
            Icon(Icons.auto_awesome, color: Colors.cyanAccent),
            SizedBox(width: 10),
            Text('Portal Keşfedildi!', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ],
        ),
        content: const Text(
          'Blokları portallardan geçirerek diğer odaya aktarabilirsin. Geçiş yapmak için aşağıdaki butonu kullan veya blokları takip et!',
          style: TextStyle(color: Colors.white70, fontSize: 15),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('ANLADIM', style: TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  // --- KAMERA VE ODA KONTROLLERİ ---
  void _updateCamera(int column) {
    if (levelData != null && levelData!.cols > 10) {
      double targetOffset = column > 8 ? _scrollController.position.maxScrollExtent : 0.0;
      _scrollController.animateTo(
        targetOffset,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  void _toggleRoom() {
    double target = _scrollController.offset > 50 ? 0.0 : _scrollController.position.maxScrollExtent;
    _scrollController.animateTo(
      target,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOutCubic,
    );
  }

  // --- LEVEL YÜKLEME VE ENGINE ---
  Future<void> _loadLevel() async {
    try {
      final String response = await rootBundle.loadString(widget.levelFile);
      final Map<String, dynamic> data = json.decode(response);
      setState(() {
        levelData = LevelData.fromJson(data);
        engine = GameEngine(
          levelData: levelData!,
          onBlockEscaped: (block) {
            setState(() {
              levelData!.blocks.removeWhere((b) => b.id == block.id);
            });
            _checkWin(); 
          },
          onWrongPortal: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Yanlış Renk!'), duration: Duration(milliseconds: 500)),
            );
          },
        );
      });
    } catch (e) {
      debugPrint("Yükleme Hatası: $e");
    }
  }

  // --- KAZANMA KONTROLÜ VE ANİMASYONLU DİALOG ---
  void _checkWin() async {
    bool isWon = levelData!.blocks.every((b) => 
      b.type.startsWith('gray') || b.type.startsWith('void')
    );

    if (isWon) {
      final prefs = await SharedPreferences.getInstance();
      int lastPassed = prefs.getInt('blockWarp_lastPassed') ?? 0;
      if (widget.currentLevel > lastPassed) {
        await prefs.setInt('blockWarp_lastPassed', widget.currentLevel);
      }

      if (!mounted) return;
      _showWinDialog();
    }
  }

  void _showWinDialog() {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      pageBuilder: (context, anim1, anim2) => const SizedBox(),
      transitionBuilder: (context, anim1, anim2, child) {
        return Transform.scale(
          scale: anim1.value,
          child: AlertDialog(
            backgroundColor: const Color(0xFF1A1A1A),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
              side: const BorderSide(color: Colors.greenAccent, width: 3),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle_outline, color: Colors.greenAccent, size: 80),
                const SizedBox(height: 20),
                const Text('MÜKEMMEL!', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 2)),
                const SizedBox(height: 30),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.greenAccent,
                    foregroundColor: Colors.black,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                    if (levelData!.nextLevel != null && levelData!.nextLevel != "menu.html") {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (c) => GameScreen(
                            levelFile: 'assets/levels/${levelData!.nextLevel}',
                            currentLevel: widget.currentLevel + 1,
                          ),
                        ),
                      );
                    } else {
                      Navigator.pop(context);
                    }
                  },
                  child: const Text('SIRADAKİ BÖLÜM', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (levelData == null) {
      return const Scaffold(backgroundColor: Colors.black, body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('Level ${widget.currentLevel}', style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                controller: _scrollController,
                scrollDirection: Axis.horizontal,
                physics: const NeverScrollableScrollPhysics(), // Kaydırma butona emanet
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: BoardWidget(
                    levelData: levelData!,
                    cellSize: cellSize,
                    onMoveAttempt: (block, dR, dC) {
                      setState(() {
                        if (engine.attemptMove(block, dR, dC)) {
                          _updateCamera(block.c);
                        }
                      });
                    },
                    
                    // --- SÜRÜKLE BIRAK ROTATE (DÜZELTİLDİ) ---
                    onRotateAttempt: (block, angle) {
                      setState(() {
                        // 90 derece döndürme matematiği: (r, c) -> (c, -r)
                        List<List<int>> rotatedCells = block.cells.map((cell) {
                          if (angle == 90) return [cell[1], -cell[0]];
                          return [-cell[1], cell[0]];
                        }).toList();

                        block.cells.clear();
                        block.cells.addAll(rotatedCells);
                      });
                    },

                    // --- SÜRÜKLE BIRAK BALYOZ (DÜZELTİLDİ) ---
                    onBreakAttempt: (block) {
                      setState(() {
                        levelData!.blocks.removeWhere((b) => b.id == block.id);
                      });
                      _checkWin();
                    },
                  ),
                ),
              ),
            ),
          ),

          // ODA GEÇİŞ BUTONU (Sadece Geniş Haritalarda)
          if (levelData!.cols > 10)
            Padding(
              padding: const EdgeInsets.only(bottom: 25),
              child: GestureDetector(
                onTap: _toggleRoom,
                child: Container(
                  width: 65,
                  height: 65,
                  decoration: BoxDecoration(
                    color: Colors.cyanAccent.withOpacity(0.1),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.cyanAccent, width: 2),
                    boxShadow: [
                      BoxShadow(color: Colors.cyanAccent.withOpacity(0.2), blurRadius: 10, spreadRadius: 2)
                    ],
                  ),
                  child: const Icon(Icons.swap_horiz, color: Colors.cyanAccent, size: 35),
                ),
              ),
            ),

          // ALT TOOLBAR (Drag objeleri buradan geliyor)
          PowerupToolbar(
            isHammerLocked: false, 
            onWatchAd: () {
              // Reklam izleme mantığı
            },
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }
}