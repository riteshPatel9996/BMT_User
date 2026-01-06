import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';

class CategoryFilterWidget extends ConsumerWidget {
  const CategoryFilterWidget(
      {super.key,
      this.icon,
      required this.text,
      required this.tagId,
      required this.isSelected,
      required this.onTap,
      this.iconSvg});
  final IconData? icon;
  final String? iconSvg;
  final String text;
  final int? tagId;
  final bool isSelected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(
                color:
                    isSelected ? Colors.transparent : const Color(0xffCACACA),
              ),
              color: isSelected ? const Color(0xffCACACA) : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: iconSvg != null
                  ? SvgPicture.string(
                      iconSvg ?? '',
                      height: 24,
                      width: 24,
                      colorFilter: ColorFilter.mode(
                        isSelected ? Colors.white : AppColors.secondary,
                        BlendMode.srcIn,
                      ),
                    )
                  : Icon(
                      icon,
                      color:
                          isSelected ? Colors.white : AppColors.secondary,
                      size: 24,
                    ),
            ),
          ),
        ),
        verticalSpaceSmall,
        SizedBox(
          width: 65,
          child: Text(
            text,
            style: appTextTheme.displaySmall
                ?.copyWith(color: AppColors.secondary),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        // Text(
        //   text,
        //   style: appTextTheme.displaySmall
        //       ?.copyWith(color: const Color(0xff6A6A6A)),
        //   textAlign: TextAlign.center,
        // ),
      ],
    );
  }
}
