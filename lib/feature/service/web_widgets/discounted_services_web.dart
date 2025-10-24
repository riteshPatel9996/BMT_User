import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/home/providers/discounted_services_provider.dart';
import 'package:bookmytask/feature/service/web_widgets/service_card_with_title.dart';
import 'package:bookmytask/feature/service/web_widgets/services_list_web_shimmer.dart';
import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:bookmytask/feature/task/providers/selected_discount_category_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DiscountedServicesListWeb extends ConsumerStatefulWidget {
  const DiscountedServicesListWeb({super.key, required this.categoryId});
  final int? categoryId;

  @override
  ConsumerState<DiscountedServicesListWeb> createState() =>
      _DiscountedServicesListWebState();
}

class _DiscountedServicesListWebState extends ConsumerState<DiscountedServicesListWeb> {

  @override
  Widget build(BuildContext context) {
    final selectedDiscountedCategoryId =ref.watch(selectedDiscountedCategoryProvider);
    final selectedIconAndName= ref.watch(selectedDiscountedCategoryIconAndName);
    final discountService =ref.watch(discountedOfferingsServicesProvider(DiscountedOfferingsParams(
      categoryId: selectedDiscountedCategoryId,
      includeFreeDiscounts: true,
    )));
    return Expanded(
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                selectedIconAndName?['icon'] ?? Icons.local_offer,
                color: AppColors.primary,
                size: 16,
              ),
              horizontalSpaceTiny,
              Text(
                selectedIconAndName?['name'] ?? "All",
                style: (appTextTheme.displaySmall)?.copyWith(
                  fontSize: 12,
                  color: AppColors.primary,
                ),
              ),
              horizontalSpaceSmall,
              const Expanded(
                  child: Padding(
                padding: EdgeInsets.only(top: 8.0, bottom: 8),
                child: Divider(
                  color: AppColors.primary,
                ),
              )),
            ],
          ),
          verticalSpaceMedium,
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height *
                  0.8, // 70% of screen height
            ),
            child: discountService.when(
              data: (services) {
                if (services?.isEmpty ?? true) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32.0),
                      child: Text('No services found for this category'),
                    ),
                  );
                }
                List<ServiceModel> filteredServices = services ?? [];
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: ListView.separated(
                        itemCount: filteredServices.length,
                        itemBuilder: (context, index) {
                          final service = filteredServices[index];
                          return ServiceCardWithTitle(
                              service: service, categoryId: widget.categoryId ?? 0);
                        },
                        separatorBuilder: (context, index) =>
                            verticalSpaceMedium,
                      ),
                    ),
                  ],
                );
              },
              error: (error, stackTrace) => Center(
                child: Text('Error: ${error.toString()}'),
              ),
              loading: () => const ServiceCardShimmer(),
            ),
          ),
        ],
      ),
    );
  }
}
