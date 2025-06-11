import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:responsive_framework/responsive_framework.dart';

import '../../../../../core/constants/paths.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/text_theme.dart';

class SearchProfileBar extends ConsumerWidget {
  const SearchProfileBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
    return TextField(
      style: appTextTheme.labelMedium?.copyWith(
        fontSize: isMobile
            ? 12
            : isTablet
                ? 14
                : 18,
        color: Colors.black,
      ),
      decoration: InputDecoration(
        hintText: 'Try searching for "car deep cleaning"',
        hintStyle: appTextTheme.labelMedium?.copyWith(
          fontSize: isMobile
              ? 12
              : isTablet
                  ? 14
                  : 18,
          color: const Color(0xff6A6A6A),
        ),
        prefixIcon: Padding(
          padding:
               EdgeInsets.only(top: isMobile ? 8: isTablet ? 10: 12, bottom:isMobile ? 8: isTablet ? 10: 12,
                   left: isMobile ? 16: isTablet ? 20:26, right: isMobile ? 6: isTablet ? 8:10),
          child: Icon(
            Icons.search,
            size: isMobile
                ? 16
                : isTablet
                    ? 20
                    : 24,
            color: AppColors.greyColor2,
          ),
        ),
        suffixIcon: Padding(
          padding: const EdgeInsets.only(right: 6),
          child: SvgPicture.asset(
            SvgPaths.searchIcon,
            width: isMobile ? 20:isTablet ? 30: 40,
            height: isMobile ? 20:isTablet ? 30: 40,
          ),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(50),
          borderSide:
              const BorderSide(color: AppColors.orangeColor, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(50),
          borderSide:
              const BorderSide(color: AppColors.orangeColor, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(50),
          borderSide:
              const BorderSide(color: AppColors.orangeColor, width: 1.5),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(50),
          borderSide:
              const BorderSide(color: AppColors.orangeColor, width: 1.5),
        ),
      ),
    );
  }
}
