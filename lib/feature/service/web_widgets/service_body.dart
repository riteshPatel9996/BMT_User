import 'package:bookmytask/feature/home/widgets/discount_sercvices_widget.dart';
import 'package:bookmytask/feature/service/web_widgets/discount_category_filter_web.dart';
import 'package:bookmytask/feature/service/web_widgets/discounted_services_web.dart';
import 'package:bookmytask/feature/service/web_widgets/happy_hour_category_filter_web.dart';
import 'package:bookmytask/feature/service/web_widgets/happy_hour_services_web.dart';
import 'package:bookmytask/feature/service/web_widgets/service_list_web.dart';
import 'package:bookmytask/feature/service/web_widgets/service_web_highlight_promotions.dart';
import 'package:bookmytask/feature/service/web_widgets/task_category_filter_web.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/theme/text_theme.dart';
import '../../../../../core/utility/design_utility.dart';
import '../../home/providers/categories_provider.dart';
import '../../home/widgets/app_promotion.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class TaskCategoriesWebBodyPage extends ConsumerStatefulWidget {
  TaskCategoriesWebBodyPage({
    required this.categoryId,
    this.isComeFromDiscountedServices = false,
    this.isComeFromHappyHourServices = false,
    this.serviceId,
  });

  final bool isComeFromDiscountedServices;
  final bool isComeFromHappyHourServices;
  final int? serviceId;
  final int categoryId;
  @override
  ConsumerState<TaskCategoriesWebBodyPage> createState() =>
      _TaskCategoriesWebBodyPageState();
}

class _TaskCategoriesWebBodyPageState
    extends ConsumerState<TaskCategoriesWebBodyPage> {
  @override
  Widget build(BuildContext context) {
    // For discounted/happy hour services (categoryId = 0), we don't need to fetch category details
    final shouldFetchCategory = widget.categoryId != 0;
    final categoryDetails = shouldFetchCategory 
        ? ref.watch(categoryDetailsProvider(widget.categoryId))
        : null;

    // Get the appropriate category name based on context
    String getCategoryName() {
      if (widget.isComeFromDiscountedServices) {
        return "Today's discounted tasks";
      } else if (widget.isComeFromHappyHourServices) {
        return "Happy Hour deals";
      } else if (shouldFetchCategory && categoryDetails != null) {
        return categoryDetails.when(
          data: (category) => category.name,
          loading: () => "Loading...",
          error: (error, stack) => "Error",
        );
      } else {
        return "Services";
      }
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 121),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  widget.isComeFromDiscountedServices
                      ? const DiscountCategoryFilterWeb()
                      : widget.isComeFromHappyHourServices
                          ? const HappyHourCategoryFilterWeb()
                          : const TaskCategoryFilterWeb(),
                ],
              ),
              horizontalSpaceMedium,
              Expanded(
                  child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  widget.isComeFromDiscountedServices
                      ? DiscountedServicesListWeb(
                      categoryId: widget.categoryId == 0 ? 0 : widget.categoryId,
                  )
                      : widget.isComeFromHappyHourServices
                          ? HappyHourServicesListWeb(
                              categoryId: widget.categoryId == 0 ? null : widget.categoryId)
                          : ServicesListWeb(categoryId: widget.categoryId, serviceId: widget.serviceId),
                  horizontalSpaceMedium,
                  // For categoryId = 0, use the dynamic category name
                  shouldFetchCategory && categoryDetails != null
                      ? categoryDetails.when(
                          data: (category) => ServiceWebHighlightPromotions(
                            categoryName: category.name,
                            categoryImage: category.imageUrl,
                            isComeFromDiscountedServices:
                                widget.isComeFromDiscountedServices,
                            isComeFromHappyHourServices:
                                widget.isComeFromHappyHourServices,
                          ),
                          loading: () => ServiceWebHighlightPromotions(
                              categoryName: 'Loading...',
                              isComeFromDiscountedServices:
                                  widget.isComeFromDiscountedServices,
                              isComeFromHappyHourServices:
                                  widget.isComeFromHappyHourServices),
                          error: (error, stack) => ServiceWebHighlightPromotions(
                              categoryName: 'Error',
                              isComeFromDiscountedServices:
                                  widget.isComeFromDiscountedServices,
                              isComeFromHappyHourServices:
                                  widget.isComeFromHappyHourServices),
                        )
                      : ServiceWebHighlightPromotions(
                          categoryName: getCategoryName(),
                          isComeFromDiscountedServices:
                              widget.isComeFromDiscountedServices,
                          isComeFromHappyHourServices:
                              widget.isComeFromHappyHourServices,
                        ),
                ],
              )),
            ],
          ),
        ),
        verticalSpaceLarge120,
        Align(
          alignment: Alignment.center,
          child: Text(
            "Looking for Something Else?",
            textAlign: TextAlign.center,
            style: appTextTheme.titleLarge?.copyWith(fontSize: kIsWeb ? 32 : 32.sp),
          ),
        ),
        verticalSpaceMediumLarge,
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 121),
          child: DiscountServicesWidget(),
        ),
        verticalSpaceLarge120,
        const AppPromotion(),
        verticalSpaceLarge120,
      ],
    );
  }
}
