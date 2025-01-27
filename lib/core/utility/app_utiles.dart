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
        padding: const EdgeInsets.symmetric(vertical: 24.0, horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(30), topRight: Radius.circular(30)),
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

  static void showCustomDialog({
    required BuildContext context,
    required Widget child,
    double? maxWidth,
    double? maxHeight,
    bool isDismissible = true,
    VoidCallback? onClose,
  }) {
    final screenWidth = MediaQuery.of(context).size.width;
    showDialog(
      context: context,
      barrierDismissible: isDismissible,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          backgroundColor: Colors.white,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                constraints: BoxConstraints(
                  maxWidth: maxWidth ?? (screenWidth > 900 ? 600 : screenWidth * 0.9),
                  maxHeight: maxHeight ?? (screenWidth > 600 ? 500 : screenWidth * 0.4),
                ),
                child: child,
              ),
              Positioned(
                right: 0,
                top: -40,
                child: GestureDetector(
                  onTap: onClose ?? () => Navigator.of(context).pop(),
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    child: const Icon(Icons.close, size: 24),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
