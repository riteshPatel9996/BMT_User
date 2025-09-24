import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/text_theme.dart';
import '../../../../core/utility/design_utility.dart';
import '../../providers/discounted_services_provider.dart';
import '../../widgets/task_card.dart';

class DiscountServicesSection extends ConsumerWidget {
  const DiscountServicesSection({ super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);

    final discountService = ref.watch(discountedOfferingsServicesProvider(
        const DiscountedOfferingsParams(
            categoryId: null, includeFreeDiscounts: true, limit: 5)));


    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Today’s discounted tasks",
                    style: appTextTheme.bodyMedium?.copyWith(
                      color: AppColors.primary,
                      fontSize: isMobile
                          ? 18
                          : isTablet
                              ? 24
                              : 32,
                    ),
                  ),
                ),
              ),
              Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                      border: Border.all(width: 1, color: AppColors.thirdColor),
                      borderRadius: BorderRadius.circular(4)),
                  child: Text(
                    'View all',
                    style: appTextTheme.labelMedium?.copyWith(
                        fontFamily: "Ubuntu",
                        color: AppColors.primary,
                        fontSize: isMobile ? 12 : 18),
                  ))
            ],
          ),
          isMobile ? verticalSpaceMedium : verticalSpaceSemiLarge,
          if (isMobile || isTablet)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(15, (index) {
                  return const Padding(
                      padding: EdgeInsets.only(right: 12),
                      child: TaskCard(
                        isMobile: true,
                        isDiscounted: true,
                      ));
                }),
              ),
            )
          else
            Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(
                    5,
                    (index) => const Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(right: 16.0, bottom: 16.0),
                        child: TaskCard(isMobile: false, isDiscounted: true),
                      ),
                    ),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(
                    5,
                    (index) => const Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(right: 16.0),
                        child: TaskCard(isMobile: false, isDiscounted: true),
                      ),
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
