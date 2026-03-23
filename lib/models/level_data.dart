import 'block_model.dart';
import 'portal_model.dart';

class LevelData {
  final String? nextLevel;
  final int rows;
  final int cols;
  final List<PortalModel> portals;
  final List<BlockModel> blocks;

  LevelData({
    this.nextLevel,
    required this.rows,
    required this.cols,
    required this.portals,
    required this.blocks,
  });

  factory LevelData.fromJson(Map<String, dynamic> json) {
    return LevelData(
      nextLevel: json['nextLevel'],
      rows: json['rows'] ?? 8,
      cols: json['cols'] ?? 8,
      // Güvenli (Type Cast) dönüşümler
      portals: (json['portals'] as List).map((e) => PortalModel.fromJson(e as Map<String, dynamic>)).toList(),
      blocks: (json['blocks'] as List).map((e) => BlockModel.fromJson(e as Map<String, dynamic>)).toList(),
    );
  }
}