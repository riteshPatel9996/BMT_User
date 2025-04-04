import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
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
    return Padding(
      padding: EdgeInsets.all(8),
      child: Column(
        children: [
          InkWell(
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xfff2f2f2),
                borderRadius: BorderRadius.circular(5),
                border: Border.all(width: 1, color: const Color(0xffCACACA)),
              ),
              child: IntrinsicHeight(
                child: Row(
                  children: [
                    SvgPicture.asset(icon),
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
                              color: const Color(0xff6A6A6A),
                            ),
                          ),
                          if (subtitle != null)
                            Text(
                              subtitle!,
                              style: appTextTheme.labelMedium?.copyWith(
                                color: const Color(0xff6A6A6A),
                              ),
                            ),
                          if (balance != null)
                            Text(
                              "Balance $balance",
                              style: appTextTheme.labelMedium?.copyWith(
                                color: const Color(0xff6A6A6A),
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (showAddButton)
               const Icon(
              Icons.add_circle_outline_rounded,
              color: AppColors.primary,
            )
                    else if (showArrow)
                      const Icon(Icons.keyboard_arrow_down_rounded),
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