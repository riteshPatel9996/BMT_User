import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/symmetric_padding.dart';
import 'package:flutter/material.dart';

class CategoryServiceCard extends StatelessWidget {
  const CategoryServiceCard({
    super.key,
    required this.title,
    this.subtitle,
    required this.price,
    required this.duration,
    required this.features,
    this.hasDiscount = false,
    required this.onViewDetailsTap,
    required this.onAddTaskTap,
  });
  final String title;
  final String? subtitle;
  final String price;
  final String duration;
  final List<String> features;
  final bool hasDiscount;
  final VoidCallback onViewDetailsTap;
  final VoidCallback onAddTaskTap;

  @override
  Widget build(BuildContext context) {
    return SymmetricPadding.horizontal(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasDiscount)
            Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0XFFFFBB00),
                      Color(0XFFFF9800),
                    ],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Flat 25% off',
                  style: appTextTheme.titleSmall?.copyWith(fontSize: 14),
                )),
          if (!hasDiscount)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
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
                '12% Discount',
                style: appTextTheme.bodySmall?.copyWith(
                  color: Colors.white,
                ),
              ),
            ),
          if (hasDiscount) verticalSpaceSmall,
          if (!hasDiscount) verticalSpaceSmall,
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade400),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      clipBehavior: Clip.antiAlias,
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        color: Colors.purple.shade700,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Image.network(
                          'https://img.freepik.com/premium-vector/service-vector-flat-icon-design-illustration-symbol-white-background-eps-10-file_848977-1434.jpg?semt=ais_hybrid'),
                    ),
                    horizontalSpaceSmall,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  title,
                                  style: appTextTheme.titleLarge
                                      ?.copyWith(fontSize: 14),
                                ),
                                if (subtitle != null) verticalSpaceTiny,
                                if (subtitle != null)
                                  Text(
                                    subtitle ?? '',
                                    style: appTextTheme.displaySmall?.copyWith(
                                        fontSize: 10,
                                        color: AppColors.greyColor2),
                                  ),
                              ],
                            ),
                          ),
                          verticalSpaceSmall,
                          Row(
                            children: [
                              if (subtitle != null)
                                Text(
                                  '₹150',
                                  style: appTextTheme.headlineSmall?.copyWith(
                                      decoration: TextDecoration.lineThrough,
                                      color: Colors.grey.shade400),
                                ),
                              horizontalSpaceSmall,
                              Text(
                                '₹150 / 30 minutes',
                                style: appTextTheme.headlineSmall,
                              ),
                            ],
                          ),
                          verticalSpaceSmall,
                          Row(
                            children: [
                              Expanded(
                                child: SizedBox(
                                  height: 26,
                                  child: OutlinedButton(
                                    onPressed: onViewDetailsTap,
                                    style: OutlinedButton.styleFrom(
                                      side: BorderSide(
                                          color: AppColors.greyColor2),
                                    ),
                                    child: Text(
                                      'View details',
                                      style: appTextTheme.headlineSmall
                                          ?.copyWith(
                                              color: AppColors.greyColor2),
                                    ),
                                  ),
                                ),
                              ),
                              horizontalSpaceSmall,
                              Expanded(
                                child: SizedBox(
                                  height: 26,
                                  child: ElevatedButton(
                                    onPressed: onAddTaskTap,
                                    style: ElevatedButton.styleFrom(
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10),
                                      backgroundColor: AppColors.primary,
                                    ),
                                    child: Text(
                                      'Add task',
                                      style: appTextTheme.headlineSmall
                                          ?.copyWith(color: Colors.white),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                verticalSpaceSmall,
                Divider(color: AppColors.greyColor2),
                verticalSpaceSmall,
                ...features.map((feature) => Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '•  ',
                            style: appTextTheme.headlineSmall
                                ?.copyWith(color: AppColors.greyColor2),
                          ),
                          Expanded(
                            child: Text(
                              feature,
                              style: appTextTheme.headlineSmall
                                  ?.copyWith(color: AppColors.greyColor2),
                            ),
                          ),
                        ],
                      ),
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
