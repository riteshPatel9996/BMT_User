import 'package:flutter/material.dart';
import '../theme/text_theme.dart';

class AppUtils {
  static bool emailValidation(String value) {
    final validEmail = RegExp(r"^[a-zA-Z0-9.]+@[a-zA-Z0-9]+\.[a-zA-Z]+");
    return validEmail.hasMatch(value);
  }

  static Widget ContainerActionButton({
    required String text,
    required BuildContext context,
    required Function() onPressed,
  }) {
    return Container(
        width: double.infinity,
        padding:
        const EdgeInsets.symmetric(vertical: 24.0, horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(30),
              topRight: Radius.circular(30)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 8.0,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ElevatedButton(
            onPressed: () {
              onPressed();
            },
            child: Text(
              text,
              style: appTextTheme.bodyMedium,
            )));
  }
}