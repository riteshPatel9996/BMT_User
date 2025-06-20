import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:responsive_framework/responsive_framework.dart';

import '../../../core/theme/app_colors.dart';

class ProfileMenuItem extends StatelessWidget {
  final String icon;
  final String title;
  final VoidCallback onTap;
  final bool? isSelected;

  const ProfileMenuItem({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
    
    // Check if we're in a constrained width situation (like in a horizontal list)
    final isConstrained = MediaQuery.of(context).size.width < 100 || 
                         (context.findAncestorWidgetOfExactType<SizedBox>()?.width ?? double.infinity) <= 50;

    final fontSize = isMobile || isTablet
        ? 18.0
        : 16.0;

    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minWidth: 40),
        child: isConstrained 
            ? Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                    color: isSelected == true
                        ? AppColors.primary
                        : const Color(0xfff2f2f2),
                    borderRadius: BorderRadius.circular(50)),
                child: SvgPicture.asset(
                    icon,
                    width: 24,
                    height: 24,
                    color: isSelected == true
                        ? Colors.white
                        : const Color(0xff6A6A6A)),
              )
            : Row(
                children: [
                  isMobile || isTablet
                      ? Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                              color: const Color(0xfff2f2f2),
                              borderRadius: BorderRadius.circular(50)),
                          child: SvgPicture.asset(icon,
                              width: isMobile ? 20 : 22,
                              height: isMobile ? 20 : 22,
                              color: isSelected == true
                                  ? isMobile || isTablet ? AppColors.primary : Colors.white
                                  : const Color(0xff6A6A6A)),
                        )
                      : Container(
                          decoration: BoxDecoration(
                              color: isSelected == true
                                  ? AppColors.primary
                                  : const Color(0xfff2f2f2),
                              borderRadius: BorderRadius.circular(50)),
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Center(
                                child: SvgPicture.asset(icon,
                                    width: 24,
                                    height: 24,
                                    color: isSelected == true
                                        ? Colors.white
                                        : const Color(0xff6A6A6A))),
                          )),
                  horizontalSpaceSmall,
                  Expanded(
                      child: Text(
                    title,
                    overflow: TextOverflow.ellipsis,
                    style: appTextTheme.labelMedium?.copyWith(
                        fontSize: fontSize,
                        color: isSelected == true
                            ? AppColors.primary
                            : const Color(0xff6A6A6A)),
                  )),
                ],
              ),
      ),
    );
  }
}
