import 'package:flutter/material.dart';

class AppColors {
  // Klasik Renkler
  static const Color yellow = Color(0xFFFFE600);
  static const Color blue = Color(0xFF0044FF);
  static const Color red = Color(0xFFFF003C);
  static const Color purple = Color(0xFFB000FF);
  static const Color green = Color(0xFF00FF26);
  static const Color cyan = Color(0xFFFF00AA);
  static const Color orange = Color(0xFFFF7B00);
  
  // Gri Engeller
  static const Color gray = Color(0xFF7F8C8D);
  
  // Void (Boş) Bloklar
  static const Color voidColor = Colors.black;

  // Arayüz
  static const Color background = Color(0xFF151522);
  static const Color boardBackground = Color(0xFF1A1A2E);
  static const Color border = Color(0xFF3F3F5A);

  static Color getColorByType(String type) {
    if (type.startsWith('gray')) return gray;
    if (type.startsWith('void')) return voidColor;
    
    switch (type) {
      case 'yellow': return yellow;
      case 'blue': return blue;
      case 'red': return red;
      case 'purple': return purple;
      case 'green': return green;
      case 'cyan': return cyan;
      case 'orange': return orange;
      default: return Colors.white;
    }
  }
}