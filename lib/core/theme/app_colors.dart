import 'package:material_ui/material_ui.dart';

/// 成篇的纸面配色：米白、浅灰、炭黑，以低饱和绿作点缀。
/// 刻意避开常见「AI 工具」的蓝紫渐变与纯黑底高饱和强调色。
abstract final class AppColors {
  static const paper = Color(0xFFF1EFE8);
  static const paperSunken = Color(0xFFE7E3D9);
  static const ink = Color(0xFF2A2926);
  static const inkMuted = Color(0xFF6A6560);
  static const inkFaint = Color(0xFF8E887F);
  static const hairline = Color(0xFFD8D3C9);
  static const moss = Color(0xFF3F5A4A);
  static const mossSoft = Color(0xFF5C7366);
  static const clay = Color(0xFF8A5346);
}
