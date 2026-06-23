import 'package:flutter/material.dart';

class CategoryIcons {
  static IconData getIcon(String? categoryName) {
    switch (categoryName) {
      // 支出
      case '飲食':
        return Icons.restaurant_rounded;
      case '交通':
        return Icons.directions_car_rounded;
      case '娛樂':
        return Icons.music_note_rounded;
      case '購物':
        return Icons.shopping_bag_rounded;
      case '醫療':
        return Icons.local_hospital_rounded;
      case '帳單':
        return Icons.receipt_rounded;
      // 收入
      case '薪水':
        return Icons.attach_money_rounded;
      case '獎金':
        return Icons.star_rounded;
      case '兼職':
        return Icons.work_rounded;
      case '投資':
        return Icons.trending_up_rounded;
      case '發票':
        return Icons.receipt_long_rounded;
      default:
        return Icons.category_rounded;
    }
  }

  static Color getColor(String? categoryName) {
    switch (categoryName) {
      // 支出
      case '飲食':
        return const Color(0xFFFF7043);
      case '交通':
        return const Color(0xFF42A5F5);
      case '娛樂':
        return const Color(0xFFAB47BC);
      case '購物':
        return const Color(0xFFEC407A);
      case '醫療':
        return const Color(0xFFEF5350);
      case '帳單':
        return const Color(0xFF5C6BC0);
      // 收入
      case '薪水':
        return const Color(0xFF4CAF50);
      case '獎金':
        return const Color(0xFFFFC107);
      case '兼職':
        return const Color(0xFF26A69A);
      case '投資':
        return const Color(0xFF1E88E5);
      case '發票':
        return const Color(0xFF66BB6A);
      default:
        return const Color(0xFF78909C);
    }
  }
}
