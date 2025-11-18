import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:bookmytask/feature/task/providers/selected_discount_category_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../../core/provider/guest_login_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/text_theme.dart';
import '../../../../core/utility/design_utility.dart';
import '../../../auth/widgets/login_web_modal.dart';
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
            categoryId: null, includeFreeDiscounts: true, limit: 10)));

    return discountService.when(
      data: (services) {
        return Padding(
          padding:
              EdgeInsets.symmetric(horizontal: isMobile || isTablet ? 16 : 121),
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
                      if (kIsWeb) {
                        final isLoggedIn = ref.read(isLoggedInProvider);
                        if (isLoggedIn) {
                          ref
                              .read(selectedDiscountedCategoryProvider.notifier)
                              .state = null;
                          context.router.push(TaskCategoriesWebRoute(
                              categoryId: 0,
                              isComeFromDiscountedServices: true));
                        } else {
                          showDialog(
                            context: context,
                            builder: (context) => const LoginWebModal(),
                          );
                        }
                      } else {
                        if (AuthGuard.requireAuth(context, ref)) {
                          ref
                              .read(selectedDiscountedCategoryProvider.notifier)
                              .state = null;
                          context.router.push(TaskCategoriesRoute(
                              categoryId: 0,
                              isComeFromDiscountedServices: true));
                        }
                      }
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
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: (services ?? [])
                      .take(10)
                      .toList()
                      .map((service) => TaskCard(
                            width: 226,
                            isMobile: false,
                            isDiscounted: true,
                            service: service,
                          ))
                      .toList(),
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
