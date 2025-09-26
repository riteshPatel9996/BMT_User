import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:bookmytask/feature/task/providers/selected_discount_category_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/text_theme.dart';
import '../../../../core/utility/design_utility.dart';
import '../../providers/discounted_services_provider.dart';
import '../../widgets/task_card.dart';

class DiscountServicesSection extends ConsumerWidget {
  DiscountServicesSection({super.key, this.color});
  Color? color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);

    final discountService = ref.watch(discountedOfferingsServicesProvider(
        const DiscountedOfferingsParams(
            categoryId: null, includeFreeDiscounts: true, limit: 6)));

    return discountService.when(
      data: (services) {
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
                  GestureDetector(
                    onTap: () {
                      ref
                          .read(selectedDiscountedCategoryProvider.notifier)
                          .state = null;
                      context.router.push(TaskCategoriesRoute(
                          categoryId: 0,
                          categoryName: "Today's Discounted tasks",
                          isComeFromDiscountedServices: true));
                    },
                    child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                            border: Border.all(
                                width: 1, color: AppColors.thirdColor),
                            borderRadius: BorderRadius.circular(4)),
                        child: Text(
                          'View all',
                          style: appTextTheme.labelMedium?.copyWith(
                              fontFamily: "Ubuntu",
                              color: AppColors.primary,
                              fontSize: isMobile ? 12 : 18),
                        )),
                  )
                ],
              ),
              isMobile ? verticalSpaceMedium : verticalSpaceSemiLarge,
              if (isMobile || isTablet)
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: List.generate(services?.length ?? 0, (index) {
                      return Padding(
                          padding: const EdgeInsets.only(right: 12),
                          child: TaskCard(
                            color: color ?? const Color(0xffF2F2F2),
                            isMobile: true,
                            isDiscounted: true,
                            service: services?[index],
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
                        (index) => Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(
                                right: 16.0, bottom: 16.0),
                            child: TaskCard(
                                isMobile: false,
                                isDiscounted: true,
                                service: services?[index]),
                          ),
                        ),
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(
                        5,
                        (index) => Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(right: 16.0),
                            child: TaskCard(
                                isMobile: false,
                                isDiscounted: true,
                                service: services?[index]),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (error, stack) => const SizedBox.shrink(),
    );
  }
}
