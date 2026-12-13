import 'package:material_ui/material_ui.dart';

abstract final class AppElevation {
  static const double none = 0.0;
  static const double low = 1.0;
  static const double medium = 4.0;
  static const double high = 8.0;

  static const List<BoxShadow> subtleShadow = <BoxShadow>[
    BoxShadow(
      color: Color(0x40000000),
      blurRadius: 16,
      offset: Offset(0, 6),
    ),
  ];
}
