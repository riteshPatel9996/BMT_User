import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

import '../../../core/theme/app_colors.dart';

class ProfileMenuItem extends StatelessWidget {
  final String icon;
  final String title;
  final VoidCallback onTap;
  bool? isSelected;

  ProfileMenuItem({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Row(
        children: [
          Container(
              decoration: BoxDecoration(
                  color: isSelected == true
                      ? AppColors.primary
                      : const Color(0xfff2f2f2),
                  borderRadius: BorderRadius.circular(50)),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Center(
                    child: SvgPicture.asset(icon,
                        width: 20,
                        height: 20,
                        color: isSelected == true
                            ? Colors.white
                            : const Color(0xff6A6A6A))),
              )),
          horizontalSpaceSmall,
          Expanded(
              child: Text(
            title,
            style: appTextTheme.labelMedium?.copyWith(
                color:
                    isSelected == true ? AppColors.primary : const Color(0xff6A6A6A)),
          )),
        ],
      ),
    );
  }
}
