import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class CustomCheckbox extends StatelessWidget {
  final bool value;
  final ValueChanged<bool?>? onChanged;
  final double size;
  final Color? activeColor;
  final Color? activeBorderColor;
  final Color? inactiveBorderColor;
  final Color? inactiveColor;
  final Color? checkColor;
  final double borderRadius;

  const CustomCheckbox({
    Key? key,
    required this.value,
    this.onChanged,
    this.size = 20.0,
    this.activeColor,
    this.activeBorderColor,
    this.inactiveBorderColor,
    this.inactiveColor,
    this.checkColor,
    this.borderRadius = 3.0,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged?.call(!value),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(
              color: value 
                  ? (activeBorderColor ?? AppColors.primary)
                  : (inactiveBorderColor ?? Colors.grey[400]!),
              width: 2,
            ),
            color: value 
                ? (activeColor ?? AppColors.primary) 
                : (inactiveColor ??  Colors.white),
          ),
          child: value
              ? Icon(
                  Icons.check,
                  size: size * 0.7,
                  color: checkColor ?? Colors.white,
                )
              : null,
        ),
      ),
    );
  }
}
