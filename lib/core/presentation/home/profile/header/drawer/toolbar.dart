



import 'package:flutter/gestures.dart';

class ToolbarItem {
  final String text;
  final GestureTapCallback? onTap;

  ToolbarItem({required this.text, this.onTap});
}