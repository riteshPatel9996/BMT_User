import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomTextFieldWidget extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final IconData? prefixIcon;
  final bool? isPhone;
  final Widget? suffixIcon;
  final TextInputAction? textInputAction;
  final String? Function(String?)? validator;
  final FocusNode? focusNode;

  const CustomTextFieldWidget({
    super.key,
    required this.controller,
    required this.hintText,
    required this.prefixIcon,
    this.isPhone = false,
    this.suffixIcon,
    this.textInputAction,
    this.validator,
    this.focusNode,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      textInputAction: textInputAction,
      validator: validator,
      focusNode: focusNode,
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(
          color: AppColors.thirdColor,
          fontSize: kIsWeb ? 16 : 16.sp,
        ),
        prefixIcon: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                prefixIcon,
                color: AppColors.thirdColor,
                size: 24,
              ),
              if (isPhone ?? false) ...[
                const SizedBox(width: 8),
                Text(
                  "+91",
                  style: TextStyle(
                    fontSize: kIsWeb ? 16 : 16.sp,
                    color: AppColors.greyColor2,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  height: 24,
                  width: 1,
                  color: AppColors.thirdColor,
                ),
                const SizedBox(width: 8),
              ],
            ],
          ),
        ),
        prefixIconConstraints: BoxConstraints(
          minWidth: isPhone ?? false ? 100 : 60,
        ),
        suffixIcon: suffixIcon,
        contentPadding: const EdgeInsets.symmetric(vertical: 18),
        border: InputBorder.none,
      ),
    );
  }
}
