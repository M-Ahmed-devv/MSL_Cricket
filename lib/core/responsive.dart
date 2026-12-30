import 'package:material_ui/material_ui.dart';

double responsiveScale(BuildContext context) {
  final w = MediaQuery.of(context).size.width;
  return w >= 600 ? 1.0 : w >= 360 ? 0.9 : 0.75;
}