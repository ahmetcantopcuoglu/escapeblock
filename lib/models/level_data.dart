import 'block_model.dart';
import 'portal_model.dart';

// Boya havuzları için küçük bir yardımcı sınıf (İstersen ayrı dosyaya taşıyabilirsin)
class PaintPool {
  final String color;
  final int r;
  final int c;
  final String size;

  PaintPool({required this.color, required this.r, required this.c, required this.size});

  factory PaintPool.fromJson(Map<String, dynamic> json) {
    return PaintPool(
      color: json['color'],
      r: json['r'],
      c: json['c'],
      size: json['size'] ?? 'single',
    );
  }
}

class LevelData {
  final String? nextLevel;
  final int rows;
  final int cols;
  final List<PortalModel> portals;
  final List<BlockModel> blocks;
  final bool splitBoard;
  final int? gapCol;
  final List<dynamic>? teleportGates;
  // --- YENİ EKLENEN ALAN ---
  final List<PaintPool> paintPools; 

  LevelData({
    this.nextLevel,
    required this.rows,
    required this.cols,
    required this.portals,
    required this.blocks,
    this.splitBoard = false,
    this.gapCol,
    this.teleportGates,
    this.paintPools = const [], // Varsayılan olarak boş liste
  });

  factory LevelData.fromJson(Map<String, dynamic> json) {
    return LevelData(
      nextLevel: json['nextLevel'],
      rows: json['rows'] ?? 8,
      cols: json['cols'] ?? 8,
      splitBoard: json['splitBoard'] ?? false,
      gapCol: json['gapCol'],
      teleportGates: json['teleportGates'],
      portals: (json['portals'] as List)
          .map((e) => PortalModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      blocks: (json['blocks'] as List)
          .map((e) => BlockModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      // --- JSON'DAN OKUMA KISMI ---
      paintPools: json['paintPools'] != null
          ? (json['paintPools'] as List)
              .map((e) => PaintPool.fromJson(e as Map<String, dynamic>))
              .toList()
          : [],
    );
  }
}