import 'package:bookmytask/core/extensions/string.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/app_theme.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/symmetric_padding.dart';
import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CategoryServiceCard extends StatelessWidget {
  const CategoryServiceCard({
    super.key,
    this.subtitle,
    this.hasDiscount = false,
    this.hasMembership = false,
    required this.onViewDetailsTap,
    required this.onAddTaskTap,
    required this.service,
  });

  final String? subtitle;
  final bool hasDiscount;
  final bool hasMembership;
  final VoidCallback onViewDetailsTap;
  final VoidCallback onAddTaskTap;
  final ServiceModel service;

  @override
  Widget build(BuildContext context) {
    return SymmetricPadding.horizontal(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (service.discountValue != null && service.discountValue != 0)
            Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: getBoxDecorationByMembership(),
                child: Text(
                  service.discountType == "FLAT"
                      ? 'Flat ${service.discountValue ?? 0}% off'
                      : '${service.discountValue ?? 0}% Savings',
                  style: appTextTheme.titleSmall?.copyWith(fontSize: 15.sp),
                )),
          /*if (service.discountValue != null && service.discountValue != 0)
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
                '${service.discountValue ?? 0}% Savings',
                style: appTextTheme.bodySmall?.copyWith(
                  color: Colors.white,
                ),
              ),
            ),*/
          verticalSpaceSmall,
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
                                  service.name?.toTitleCase() ?? '-',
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
                                  '$subtitle',
                                  style: appTextTheme.headlineSmall?.copyWith(
                                      decoration: TextDecoration.lineThrough,
                                      color: Colors.grey.shade400),
                                ),
                              horizontalSpaceSmall,
                              RichText(
                                text: TextSpan(
                                  style: appTextTheme.headlineSmall,
                                  children: [
                                    if (service.discountValue != null &&
                                        service.discountValue != 0) ...[
                                      TextSpan(
                                        text: '₹${service.price ?? 0}',
                                        style: appTextTheme.headlineSmall
                                            ?.copyWith(
                                          color: const Color(0xffCACACA),
                                          decoration:
                                              TextDecoration.lineThrough,
                                        ),
                                      ),
                                      const TextSpan(text: ' '),
                                      TextSpan(
                                        text:
                                            '₹${service.finalPrice?.toStringAsFixed(2)}',
                                      ),
                                    ] else ...[
                                      TextSpan(
                                        text: '₹${service.price ?? 0}',
                                      ),
                                    ],
                                    // Duration part
                                    TextSpan(
                                      text:
                                          ' / ${service.duration ?? '-'} ${(service.duration ?? 0) > 1 ? service.durationUnit?.toTitleCase() ?? '-' : ''}',
                                    ),
                                  ],
                                ),
                              )
                            ],
                          ),
                          verticalSpaceSmall,
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: onViewDetailsTap,
                                  style: OutlinedButton.styleFrom(
                                    padding: EdgeInsets.zero,
                                    side: const BorderSide(
                                        color: AppColors.greyColor2),
                                  ),
                                  child: Text(
                                    'View details',
                                    style: appTextTheme.headlineSmall?.copyWith(
                                        color: AppColors.greyColor2,
                                        fontSize: 16.sp),
                                  ),
                                ),
                              ),
                              horizontalSpaceTiny,
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: onAddTaskTap,
                                  style: ElevatedButton.styleFrom(
                                    padding: EdgeInsets.zero,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    backgroundColor: AppColors.primary,
                                  ),
                                  child: Text(
                                    'Add task',
                                    style: appTextTheme.headlineSmall?.copyWith(
                                        color: Colors.white, fontSize: 16.sp),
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
                const Divider(color: AppColors.greyColor2),
                verticalSpaceSmall,
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children:
                      (service.description ?? '').split('-').map((feature) {
                    if (feature.trim().isEmpty) return const SizedBox();
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '•  ',
                          style: appTextTheme.headlineSmall?.copyWith(
                            color: AppColors.greyColor2,
                            fontSize: 16.sp,
                            height: 1.2,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            feature.trim(),
                            style: appTextTheme.headlineSmall?.copyWith(
                              color: AppColors.secondary,
                              fontSize: 15.sp,
                              height: 1.2,
                            ),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  getBoxDecorationByMembership() {
    switch (service.membershipTypeForDiscount) {
      case "Standard Members":
        return BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF61007D),
                Color(0xFFB000E3),
              ],
            ),
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(8));
      case "Club Members":
        return BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              Color(0XFFFFBB00),
              Color(0XFFFF9800),
            ],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(8),
        );
      case "Enterprise Solutions":
        return BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF61007D),
                Color(0xFFB000E3),
              ],
            ),
            color: AppColors.greyColor2,
            borderRadius: BorderRadius.circular(8));
    }
  }
}
