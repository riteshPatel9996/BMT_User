import 'package:bookmytask/core/provider/check_device_provider.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/home/models/category.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';

class ServiceItemCard extends ConsumerWidget {
  const ServiceItemCard(
      {super.key,
      required this.category,
      this.first = false,
      this.last = false});

  final CategoryModel category;
  final bool first;
  final bool last;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isMobileDevice = ref.watch(checkDeviceProvider);

    return Padding(
      padding: EdgeInsets.only(left: first ? 10 : 0, right: last ? 10 : 0),
      child: SizedBox(
        width: isMobileDevice ? 112 : 144,
        height: isMobileDevice ? 112 : 144,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 10),
              height: isMobileDevice ? 112 : 144,
              width: isMobileDevice ? 112 : 144,
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: const Color(0XFFF2F2F2), width: 1),
                borderRadius: BorderRadius.circular(12),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0xFFE9E9E9),
                    spreadRadius: 0,
                    blurRadius: 1,
                    offset: Offset(2, 2),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildCategoryIcon(isMobileDevice),
                  // Icon(
                  //   category.icon,
                  //   color: AppColors.orangeColor,
                  //   size: isMobileDevice ? 30 : 40,
                  // ),
                  Spacer(),
                  Text(
                    category.name,
                    maxLines: 3,
                    style: appTextTheme.titleSmall?.copyWith(
                        color: AppColors.greyColor2,
                        fontWeight:
                            isMobileDevice ? FontWeight.w400 : FontWeight.w500,
                        fontSize: isMobileDevice ? 14 : 16,
                        overflow: TextOverflow.ellipsis),
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryIcon(bool isMobileDevice) {
    final size = isMobileDevice ? 30.0 : 32.0;

    if (category.iconSvg != null && category.iconSvg!.isNotEmpty) {
      return SvgPicture.string(
        category.iconSvg!,
        height: category.name == "Car & Bike Care" ? 24 :size,
        width: category.name == "Car & Bike Care" ? 24 : size,
        colorFilter: const ColorFilter.mode(
          AppColors.orangeColor,
          BlendMode.srcIn,
        ),
        placeholderBuilder: (context) => Icon(
          Icons.category,
          size: size,
          color: AppColors.orangeColor,
        ),
      );
    }

    // Fallback to icon if no SVG
    return Icon(
      category.fallbackIcon ?? Icons.category,
      color: AppColors.orangeColor,
      size: size,
    );
  }
}

