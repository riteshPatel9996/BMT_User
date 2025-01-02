import 'package:bookmytask/core/provider/check_device_provider.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';

class ServiceItemCard extends ConsumerWidget {
  const ServiceItemCard({
    super.key,
    required this.categories,
    required this.index,
  });
  final List<Map<String, Object>> categories;
  final int index;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isMobileDevice = ref.watch(checkDeviceProvider);

    return Container(
      width: isMobileDevice ? 112 : 144,
      height: isMobileDevice ? 112 : 144,
      child: Column(
        children: [
          Container(
            height: isMobileDevice ? 112 : 144,
            width: isMobileDevice ? 112 : 144,
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: const Color(0XFFF2F2F2), width: 1),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.5),
                  spreadRadius: 1,
                  blurRadius: 4,
                  offset: const Offset(1, 2),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (index == 3)
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(
                        vertical: isMobileDevice ? 5 : 13,
                        horizontal: isMobileDevice ? 5 : 13,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFF61007D),
                            Color(0xFFB000E3),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            categories[index]['icon'] as IconData,
                            color: Colors.white,
                            size: isMobileDevice ? 30 : 40,
                          ),
                          horizontalSpaceTiny,
                          Expanded(
                            child: Text(
                              "Flat 30% off",
                              maxLines: 2,
                              style: appTextTheme.titleSmall
                                  ?.copyWith(color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (index != 3)
                    Padding(
                      padding: const EdgeInsets.only(left: 16, top: 16),
                      child: Icon(
                        categories[index]['icon'] as IconData,
                        color: AppColors.orangeColor,
                        size: isMobileDevice ? 30 : 40,
                      ),
                    ),
                  const Spacer(),
                  Padding(
                    padding: const EdgeInsets.only(left: 16, bottom: 10),
                    child: Text(
                      "Cleaning",
                      maxLines: 3,
                      style: appTextTheme.titleSmall?.copyWith(
                          color: AppColors.greyColor2,
                          overflow: TextOverflow.ellipsis),
                    ),
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ServiceCard extends StatelessWidget {
  final String title;
  final String iconPath;
  final VoidCallback? onTap;

  const ServiceCard({
    super.key,
    required this.title,
    required this.iconPath,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: Colors.blue.shade100),
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              offset: const Offset(2, 2),
              blurRadius: 2,
              spreadRadius: 0,
            ),
          ],
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              iconPath,
              width: 40,
              height: 40,
              colorFilter: ColorFilter.mode(
                Colors.orange.shade400,
                BlendMode.srcIn,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
