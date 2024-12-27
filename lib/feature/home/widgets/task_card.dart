import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:flutter/material.dart';

class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.isDiscounted,
  });
  final bool isDiscounted;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Discount badge
          Stack(
            children: [
              Expanded(
                child: Container(
                  width: double.infinity,
                  color: Colors.grey.shade200,
                  child: Image.asset(AppPaths.carPersonIcon),
                ),
              ),
              if (isDiscounted)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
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
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(8)),
                  child: Text(
                    'Flat 30% off',
                    style: appTextTheme.bodySmall?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
          // Task image placeholder
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'IKEA Assembly',
                  style: appTextTheme.bodyMedium?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                verticalSpaceTiny,
                Text(
                  'Starting at ₹32 an hour',
                  style: appTextTheme.titleSmall
                      ?.copyWith(color: AppColors.greyColor2),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
