import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_theme.dart';

class PaymentMethodItem extends StatelessWidget {
  final String icon;
  final String title;
  final String? subtitle;
  final bool showAddButton;
  final VoidCallback? onTap;
  final bool showArrow;
  final String? balance;

  const PaymentMethodItem({
    Key? key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.showAddButton = false,
    this.onTap,
    this.showArrow = true,
    this.balance,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
    return Padding(
      padding: EdgeInsets.all(8),
      child: Column(
        children: [
          InkWell(
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.5),
                borderRadius: BorderRadius.circular(5),
                border: Border.all(width: 1, color: const Color(0xffCACACA)),
              ),
              child: IntrinsicHeight(
                child: Row(
                  children: [
                    SvgPicture.asset(icon,),
                      const SizedBox(width: 16),
                      const VerticalDivider(
                        color: Color(0xff6A6A6A),
                        thickness: 1,
                      ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: appTextTheme.bodyMedium?.copyWith(
                              fontSize: isMobile ? 14 :isTablet ?16: 18,
                              color: const Color(0xff6A6A6A),
                            ),
                          ),
                          verticalSpaceRegular,
                          if (subtitle != null)
                            Text(
                              subtitle!,
                              style: appTextTheme.labelMedium?.copyWith(
                                fontSize: isMobile ? 14 :isTablet ?16: 18,
                                color: const Color(0xff6A6A6A),
                              ),
                            ),
                          if (balance != null)
                            Text(
                              "Balance $balance",
                              style: appTextTheme.labelMedium?.copyWith(
                                fontSize: isMobile ? 14 :isTablet ?16: 18,
                                color: const Color(0xff6A6A6A),
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (showAddButton)
                Icon(
              Icons.add_circle_outline_rounded,
               size: isMobile ? 30: isTablet ? 35: 40,
              color: AppColors.primary,
            )
                    else if (showArrow)
                       Icon(Icons.keyboard_arrow_down_rounded,size: isMobile ? 30: isTablet ? 35: 40,color: AppColors.secondary,),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
} 