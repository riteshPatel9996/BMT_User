import 'package:flutter/material.dart';
import 'package:modal_bottom_sheet/modal_bottom_sheet.dart';

class CommonBarModelSheet {
  static void show({
    required BuildContext context,
    required Widget child,
    bool expand = false,
    bool enableDrag = true,
    bool isDismissible = true,
    Color? backgroundColor,
  }) {
    showBarModalBottomSheet(
      context: context,
      expand: expand,
      enableDrag: enableDrag,
      isDismissible: isDismissible,
      backgroundColor: backgroundColor,
      builder: (context) => child,
    );
  }
}
