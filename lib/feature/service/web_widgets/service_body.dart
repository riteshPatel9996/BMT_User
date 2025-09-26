import 'package:bookmytask/feature/home/widgets/discount_sercvices_widget.dart';
import 'package:bookmytask/feature/service/web_widgets/discount_category_filter_web.dart';
import 'package:bookmytask/feature/service/web_widgets/discounted_services_web.dart';
import 'package:bookmytask/feature/service/web_widgets/service_list_web.dart';
import 'package:bookmytask/feature/service/web_widgets/service_web_highlight_promotions.dart';
import 'package:bookmytask/feature/service/web_widgets/task_category_filter_web.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/theme/text_theme.dart';
import '../../../../../core/utility/design_utility.dart';
import '../../home/widgets/app_promotion.dart';

class ServiceBodyWeb extends ConsumerStatefulWidget {
  ServiceBodyWeb(
      {required this.categoryName,
      required this.categoryId,
      required this.isComeFromDiscountedServices,
      super.key});
  int categoryId;
  String categoryName;
  final bool isComeFromDiscountedServices;
  @override
  ConsumerState<ServiceBodyWeb> createState() => _ServiceBodyState();
}

class _ServiceBodyState extends ConsumerState<ServiceBodyWeb> {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 121),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              widget.isComeFromDiscountedServices
                  ? const DiscountCategoryFilterWeb()
                  : const TaskCategoryFilterWeb(),
              horizontalSpaceMedium,
              Expanded(
                  child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  widget.isComeFromDiscountedServices ? DiscountedServicesListWeb(categoryId: widget.categoryId): ServicesListWeb(categoryId: widget.categoryId),
                  horizontalSpaceMedium,
                  ServiceWebHighlightPromotions(
                    categoryName: widget.categoryName,
                    isComeFromDiscountedServices:
                        widget.isComeFromDiscountedServices,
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
            style: appTextTheme.titleLarge?.copyWith(fontSize: 32),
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
