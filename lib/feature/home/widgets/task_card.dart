import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:flutter/material.dart';

class TaskCard extends StatelessWidget {
  final bool isMobile;
  final bool isDiscounted;
  final double width;
  final Color color;
  final bool? addIcon;

  const TaskCard(
      {super.key,
      required this.isMobile,
      required this.isDiscounted,
      this.color = const Color(0xffF2F2F2),
      this.width = 226,
      this.addIcon = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: isMobile ? 144 : width,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.all(
                  Radius.circular(8),
                ),
                child: Container(
                  height: isMobile ? 144 : 159,
                  // height: width * 0.75,
                  width: double.infinity,
                  color: Colors.grey.shade200,
                  child: Image.asset(
                    AppPaths.carPersonIcon,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              if (isDiscounted)
                Positioned(
                  top: 0,
                  left: 0,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                        horizontal: isMobile ? 8 : 18, vertical: 8),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0xFF61007D),
                          Color(0xFFB000E3),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text('Flat 30% off',
                        style: appTextTheme.titleSmall?.copyWith(
                            fontSize: isMobile ? 14 : 16, color: Colors.white)),
                  ),
                ),
              if (addIcon == true)
                Positioned(
                  top: 0,
                  right: 0,
                  child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 4, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Icon(
                        Icons.add_circle_outline_rounded,
                        size: 16,
                        color: AppColors.primary,
                      )),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    'IKEA Assembly',
                    style: appTextTheme.labelMedium?.copyWith(
                        fontWeight: isMobile
                            ? FontWeight.w400
                            : addIcon == true
                                ? FontWeight.w500
                                : FontWeight.w400,
                        fontSize: isMobile
                            ? 15
                            : addIcon == true
                                ? 16
                                : 18,
                        color: AppColors.primary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                verticalSpaceTiny,
                Flexible(
                  child: Text(
                    'Starting at ₹32 an hour',
                    style: appTextTheme.titleSmall?.copyWith(
                        fontWeight: isMobile
                            ? FontWeight.w400
                            : addIcon == true
                                ? FontWeight.w400
                                : FontWeight.w500,
                        fontSize: isMobile
                            ? 13
                            : addIcon == true
                                ? 12
                                : 16,
                        color: const Color(0xff6A6A6A)),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(height: 5),
              ],

            ),
          ),
        ],
      ),
    );
  }
}
