import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/models/money.dart';

/// The icons of things with a fixed id. All of them come from one family and
/// take the colour of the text next to them.

IconData habitIcon(String id) => switch (id) {
  'itsm' => Icons.menu_book,
  'german' => Icons.translate,
  'gym' => Icons.fitness_center,
  'code' => Icons.code,
  'content' => Icons.smartphone,
  'protein' => Icons.restaurant,
  'water' => Icons.water_drop_outlined,
  'skin' => Icons.face,
  'sleep' => Icons.bedtime_outlined,
  _ => Icons.check_circle_outline,
};

IconData moneyIcon(MoneyCategory category) => switch (category.id) {
  'warehouse' => Icons.warehouse_outlined,
  'otherIncome' => Icons.payments_outlined,
  'rent' => Icons.home_outlined,
  'food' => Icons.shopping_cart_outlined,
  'transport' => Icons.train_outlined,
  'health' => Icons.health_and_safety_outlined,
  'study' => Icons.school_outlined,
  'fun' => Icons.shopping_bag_outlined,
  _ => Icons.receipt_long_outlined,
};

/// A small grey icon in front of a line or a widget.
class ItemIcon extends StatelessWidget {
  const ItemIcon(this.icon, {super.key, this.size = 18});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) =>
      Icon(icon, size: size, color: AppColors.textMuted);
}

final _emoji = RegExp(
  r'[\u{1F000}-\u{1FAFF}\u{2600}-\u{27BF}\u{FE0F}\u{200D}]+ ?',
  unicode: true,
);

/// Without the emoji that some saved choices start with.
String plainText(String saved) => saved.replaceAll(_emoji, '');
