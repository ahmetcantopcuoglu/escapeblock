import '../core/constants/shapes.dart';

class BlockModel {
  int id;
  String type;
  int r;
  int c;
  List<List<int>> cells;

  BlockModel({
    required this.id,
    required this.type,
    required this.r,
    required this.c,
  }) : cells = List<List<int>>.from(GameShapes.getShape(type).map((e) => List<int>.from(e)));

  factory BlockModel.fromJson(Map<String, dynamic> json) {
    return BlockModel(
      id: json['id'],
      type: json['type'],
      r: json['r'],
      c: json['c'],
    );
  }
}