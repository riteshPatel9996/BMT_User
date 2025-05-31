import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/provider/check_device_provider.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:responsive_framework/responsive_framework.dart';

class SearchBarHome extends ConsumerWidget {
  const SearchBarHome({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
    final isMobileDevice = ref.watch(checkDeviceProvider);
    return TextField(
      style: appTextTheme.displayMedium?.copyWith(
        color: Colors.black,
        fontSize: isMobile ? 16: isTablet ? 20:  24,
      ),
      decoration: InputDecoration(
        hintText: 'Try searching for "car deep cleaning"',
        prefixIcon: isMobileDevice
            ? Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 10,
                ),
                child: SvgPicture.asset(
                  SvgPaths.searchIcon,
                  width: isMobileDevice ? 40 : 30,
                  height: isMobileDevice ? 40 : 30,
                ),
              )
            : const Padding(
                padding:
                    EdgeInsets.only(top: 12, bottom: 12, left: 26, right: 10),
                child: Icon(
                  Icons.search,
                  size: 40,
                  color: AppColors.greyColor2,
                ),
              ),
        suffixIcon: isMobileDevice
            ? null
            : Padding(
                padding: const EdgeInsets.only(right: 10),
                child: SvgPicture.asset(
                  SvgPaths.searchIcon,
                  width: 48,
                  height: 48,
                ),
              ),
        hintStyle: appTextTheme.displayMedium?.copyWith(
          color: const Color(0xff6A6A6A),
          fontSize: isMobile ? 16: isTablet ? 20:  24,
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
