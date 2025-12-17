import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/home/providers/discounted_services_provider.dart';
import 'package:bookmytask/feature/home/providers/search_provider.dart';
import 'package:bookmytask/feature/service/web_widgets/service_card_with_title.dart';
import 'package:bookmytask/feature/service/web_widgets/services_list_web_shimmer.dart';
import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:bookmytask/feature/task/providers/selected_discount_category_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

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
    final selectedDiscountedCategoryId = ref.watch(selectedDiscountedCategoryProvider);
    final selectedSearchResult = ref.watch(selectedSearchResultProvider);
    final iconAndName = ref.watch(selectedDiscountedCategoryIconAndName);
    
    // Get navTitle and navIcon directly from provider (computed during build, not stored in state)
    final navTitle = iconAndName?['name'] as String? ?? "All";
    final navIcon = iconAndName?['icon'];

    final discountService = ref.watch(
      discountedOfferingsServicesProvider(
        DiscountedOfferingsParams(
          categoryId: selectedDiscountedCategoryId,
          includeFreeDiscounts: true,
        ),
      ),
    );

    return Expanded(
      child: Column(
        children: [
          Row(
            children: [
              _buildIcon(navIcon),
              horizontalSpaceTiny,
              Text(
                navTitle,
                style: (appTextTheme.displaySmall)?.copyWith(
                  fontSize: kIsWeb ? 12 : 12.sp,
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
                ),
              ),
            ],
          ),
          verticalSpaceMedium,
          // Make services list scrollable while keeping category filter static
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.8,
            ),
            child: discountService.when(
              data: (services) {
                if (services == null || services.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32.0),
                      child: Text('No discounted services found for this category'),
                    ),
                  );
                }

                // Filter services based on selectedSearchResult
                List<ServiceModel> filteredServices = services;
                if (selectedSearchResult != null) {
                  final searchType = selectedSearchResult['type'] as String?;
                  final searchId = selectedSearchResult['id'] as int?;

                  if (searchType != null && searchId != null) {
                    filteredServices = services.where((service) {
                      if (searchType == 'service') {
                        return service.id == searchId;
                      } else if (searchType == 'package') {
                        return service.id == searchId;
                      }
                      return false;
                    }).toList();
                  }
                }

                if (filteredServices.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32.0),
                      child: Text('No matching discounted service found'),
                    ),
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: ListView.separated(
                        itemCount: filteredServices.length,
                        itemBuilder: (context, index) {
                          final service = filteredServices[index];
                          return ServiceCardWithTitle(
                            service: service,
                            categoryId: widget.categoryId ?? 0,
                          );
                        },
                        separatorBuilder: (context, index) => verticalSpaceMedium,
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

  Widget _buildIcon(dynamic icon) {
    if (icon == null) {
      return Icon(
        Icons.local_offer,
        color: AppColors.primary,
        size: 16,
      );
    }

    // Check if icon is IconData or String (SVG)
    if (icon is IconData) {
      return Icon(
        icon,
        color: AppColors.primary,
        size: 16,
      );
    } else if (icon is String) {
      // SVG string
      return SvgPicture.string(
        icon,
        height: 16,
        width: 16,
        colorFilter: const ColorFilter.mode(
          AppColors.primary,
          BlendMode.srcIn,
        ),
      );
    } else {
      return Icon(
        Icons.local_offer,
        color: AppColors.primary,
        size: 16,
      );
    }
  }
}
