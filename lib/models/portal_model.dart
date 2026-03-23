class PortalModel {
  String color;
  String edge;
  int? r;
  int? c;
  int size;

  PortalModel({
    required this.color,
    required this.edge,
    this.r,
    this.c,
    required this.size,
  });

  factory PortalModel.fromJson(Map<String, dynamic> json) {
    return PortalModel(
      color: json['color'],
      edge: json['edge'],
      r: json['r'],
      c: json['c'],
      size: json['size'] ?? 2,
    );
  }
}