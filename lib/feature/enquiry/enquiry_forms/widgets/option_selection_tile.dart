import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class OptionSelectionTile<T> extends StatelessWidget {
  const OptionSelectionTile({
    super.key,
    required this.title,
    this.subtitle,
    required this.onTap,
    required this.isSelected,
    required this.value,
  }) : _multiSelect = false;

  const OptionSelectionTile.multiSelect({
    super.key,
    required this.title,
    this.subtitle,
    required this.onTap,
    required this.isSelected,
    required this.value,
  }) : _multiSelect = true;

  final String title;
  final String? subtitle;
  final Function() onTap;
  final bool isSelected;
  final T value;

  final bool _multiSelect;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: isSelected ? AppColors.secondary : Colors.white,
              border: Border.all(color: const Color(0xffCACACA)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (_multiSelect) ...[
                  Container(
                    height: 16,
                    width: 16,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.primary : Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primary
                            : const Color(0xffCACACA),
                      ),
                    ),
                    child: isSelected
                        ? Icon(
                            Icons.check,
                            color:
                                isSelected ? Colors.white : AppColors.primary,
                            size: 12,
                          )
                        : null,
                  ),
                  horizontalSpaceSmall
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: appTextTheme.titleSmall?.copyWith(
                            color:
                                isSelected ? Colors.white : AppColors.primary,
                            fontSize: kIsWeb ? 14 : 14.sp),
                      ),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          style: appTextTheme.labelSmall?.copyWith(
                            color: isSelected
                                ? Colors.white
                                : AppColors.greyColor2,
                            fontSize: kIsWeb ? 12 : 12.sp,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class OthersOptionSelectionTile<T> extends StatelessWidget {
  const OthersOptionSelectionTile({
    super.key,
    required this.title,
    this.subtitle,
    required this.onTap,
    required this.isSelected,
    required this.value,
    this.textEditingController,
    this.validator,
    this.onChanged,
    this.hintText,
    this.keyboardType,
  })  : assert(
          !isSelected || (textEditingController != null && hintText != null),
          'textEditingController, and hintText must be non null if isSelected is true',
        ),
        _multiSelect = false;

  const OthersOptionSelectionTile.multiSelect({
    super.key,
    required this.title,
    this.subtitle,
    required this.onTap,
    required this.isSelected,
    required this.value,
    this.textEditingController,
    this.validator,
    this.onChanged,
    this.hintText,
    this.keyboardType,
  })  : assert(
          !isSelected || (textEditingController != null && hintText != null),
          'textEditingController, and hintText must be non null if isSelected is true',
        ),
        _multiSelect = true;

  final String title;
  final String? subtitle;
  final Function() onTap;
  final bool isSelected;
  final T value;
  final TextEditingController? textEditingController;
  final FormFieldValidator<String>? validator;
  final String? hintText;
  final void Function(String)? onChanged;
  final TextInputType? keyboardType;

  final bool _multiSelect;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: Colors.white,
              border: Border.all(
                  color:
                      isSelected ? AppColors.primary : const Color(0xffCACACA)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: !isSelected
                  ? CrossAxisAlignment.center
                  : CrossAxisAlignment.start,
              children: [
                if (_multiSelect) ...[
                  Container(
                    height: 16,
                    width: 16,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.primary : Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primary
                            : const Color(0xffCACACA),
                      ),
                    ),
                    child: isSelected
                        ? Icon(
                            Icons.check,
                            color:
                                isSelected ? Colors.white : AppColors.primary,
                            size: 12,
                          )
                        : null,
                  ),
                  horizontalSpaceSmall
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: appTextTheme.titleSmall
                            ?.copyWith(color: AppColors.primary, fontSize: kIsWeb ? 14 : 14.sp),
                      ),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          style: appTextTheme.labelSmall?.copyWith(
                            color: AppColors.greyColor2,
                            fontSize: kIsWeb ? 12 : 12.sp,
                          ),
                        ),
                      if (isSelected) ...[
                        verticalSpaceSmall,
                        TextFormField(
                          minLines: 1,
                          maxLength: null,
                          controller: textEditingController,
                          validator: validator,
                          onChanged: onChanged,
                          keyboardType: keyboardType,
                          inputFormatters: [
                            LengthLimitingTextInputFormatter(100),
                          ],
                          decoration: InputDecoration(
                            hintText: hintText,
                            hintStyle: appTextTheme.labelSmall?.copyWith(
                              color: AppColors.greyColor2,
                              fontSize: kIsWeb ? 12 : 12.sp,
                            ),
                            border: const UnderlineInputBorder(),
                            enabledBorder: const UnderlineInputBorder(
                              borderSide: BorderSide(
                                  color: AppColors.greyColor2, width: 1),
                            ),
                            focusedBorder: const UnderlineInputBorder(
                              borderSide: BorderSide(
                                  color: AppColors.primary, width: 1),
                            ),
                          ),
                        ),
                      ]
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
