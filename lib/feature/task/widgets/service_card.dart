import 'package:bookmytask/core/extensions/string.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/app_utiles.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/symmetric_padding.dart';
import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constants/paths.dart';

class CategoryServiceCard extends StatefulWidget {
  const CategoryServiceCard({
    super.key,
    required this.onViewDetailsTap,
    required this.onAddTaskTap,
    required this.service,
    this.isLoading = false,
  });

  final VoidCallback onViewDetailsTap;
  final VoidCallback onAddTaskTap;
  final ServiceModel service;
  final bool isLoading;

  @override
  State<CategoryServiceCard> createState() => _CategoryServiceCardState();
}

class _CategoryServiceCardState extends State<CategoryServiceCard> {
  Widget buildDirectPrice(ServiceModel service) {
    return RichText(
      text: TextSpan(
        style: appTextTheme.headlineSmall,
        children: [
          if (service.discountValue != null && service.discountValue != 0) ...[
            TextSpan(
              text: '₹${service.price ?? 0}',
              style: appTextTheme.headlineSmall?.copyWith(
                color: const Color(0xffCACACA),
                decoration: TextDecoration.lineThrough,
              ),
            ),
            const TextSpan(text: ' '),
          ],
          TextSpan(
            text: '₹${AppUtils.formatPrice(service.finalPrice?.toDouble())}',
          ),
          // Duration part
          TextSpan(
            text: service.unitType != null && service.unitQuantity != null
                ? " / ${service.unitQuantity} ${service.unitQuantity == 1 ? service.unitType!.toLowerCase().replaceAll(RegExp(r's$'), '') : service.unitType!.toLowerCase()}"
                : "",
          )
        ],
      ),
    );
  }

  Widget buildStartingPrice(ServiceModel service) {
    return RichText(
      text: TextSpan(
        style: appTextTheme.headlineSmall,
        children: [
          TextSpan(
            text: 'Starting from ₹${service.startingPrice ?? 0}',
          ),
        ],
      ),
    );
  }

  Widget buildPackagePrice(ServiceModel service) {
    // For packages, determine which price to show based on sub_type
    num? displayPrice;
    bool showStartingFrom = false;

    if (service.packageSubtype == "LINKED_TO_SERVICE") {
      // LINKED_TO_SERVICE: Always show starting_price
      displayPrice = service.startingPrice;
      showStartingFrom = true;
    } else if (service.packageSubtype == "DIRECT" ||
        service.packageSubtype == "MULTI_CATEGORY") {
      // DIRECT or MULTI_CATEGORY: Show final_price if available and not 0
      if (service.finalPrice != null && service.finalPrice! > 0) {
        displayPrice = service.finalPrice;
        showStartingFrom = false;
      } else {
        // Fallback to starting_price if final_price is null or 0
        displayPrice = service.startingPrice;
        showStartingFrom = true;
      }
    } else {
      // Default case: Show starting_price
      displayPrice = service.startingPrice;
      showStartingFrom = true;
    }

    return RichText(
      text: TextSpan(
        style: appTextTheme.headlineSmall,
        children: [
          TextSpan(
            text: showStartingFrom
                ? 'Starting from ₹${AppUtils.formatPrice(displayPrice?.toDouble())}'
                : '₹${AppUtils.formatPrice(displayPrice?.toDouble())}',
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SymmetricPadding.horizontal(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.service.discountValue != null &&
              widget.service.discountValue != 0)
            Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: getBoxDecorationByMembership(),
                child: Text(
                  widget.service.discountType == "FLAT"
                      ? 'Flat ${widget.service.discountValue ?? 0} off'
                      : '${widget.service.discountValue ?? 0}% Savings',
                  style: appTextTheme.titleSmall?.copyWith(
                      fontSize: kIsWeb ? 15 : 15.sp,
                      color: widget.service.membershipName == "GENERAL"
                          ? Colors.white
                          : AppColors.primary),
                )),
          verticalSpaceSmall,
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.thirdColor),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        width: 96,
                        height: 96,
                        decoration: BoxDecoration(
                            border: Border.all(color: AppColors.secondary),
                            borderRadius: BorderRadius.circular(8)),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: widget.service.imageUrl != null &&
                                  widget.service.imageUrl!.isNotEmpty
                              ? CachedNetworkImage(
                                  imageUrl: widget.service.imageUrl!,
                                  fit: BoxFit.cover,
                                  placeholder: (context, url) => Container(
                                    color: Colors.grey[200],
                                    child: const Center(
                                      child: CircularProgressIndicator(
                                        color: AppColors.primary,
                                        strokeWidth: 2,
                                      ),
                                    ),
                                  ),
                                  errorWidget: (context, url, error) =>
                                      Image.asset(
                                    AppPaths.carPersonIcon,
                                    fit: BoxFit.cover,
                                  ),
                                )
                              : Image.asset(
                                  AppPaths.carPersonIcon,
                                  fit: BoxFit.cover,
                                ),
                        ),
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
                                    widget.service.isHappyHour == true
                                        ? 'Happy Hour - ${widget.service.name?.toTitleCase()}'
                                        : widget.service.name?.toTitleCase() ??
                                            '-',
                                    style: appTextTheme.titleSmall
                                        ?.copyWith(fontSize: kIsWeb ? 14 : 14.sp),
                                  ),
                                  if (widget.service.categories != null &&
                                      widget.service.categories!.isNotEmpty &&
                                      widget.service.type == "PACKAGE") ...[
                                    verticalSpaceTiny,
                                    Text(
                                      widget.service.categories!.join(' / '),
                                      style:
                                          appTextTheme.displaySmall?.copyWith(
                                        fontSize: kIsWeb ? 10 : 10.sp,
                                        color: AppColors.secondary,
                                      ),
                                    ),
                                  ]
                                ],
                              ),
                            ),
                            widget.service.type == "PACKAGE"
                                ? verticalSpaceSmall
                                : verticalSpaceLessThanRegular,
                            Row(
                              children: [
                                widget.service.type == "PACKAGE"
                                    ? buildPackagePrice(widget.service)
                                    : widget.service.pricingType == "DIRECT" ||
                                            widget.service.pricingType ==
                                                "MULTI_CATEGORY"
                                        ? buildDirectPrice(widget.service)
                                        : buildStartingPrice(widget.service),
                              ],
                            ),
                            widget.service.type == "PACKAGE"
                                ? verticalSpaceSmall
                                : verticalSpaceLessThanRegular,
                            Row(
                              children: [
                                widget.service.type == "PACKAGE"
                                    ? const SizedBox.shrink()
                                    : Expanded(
                                        child: InkWell(
                                        splashColor: AppColors.thirdColor,
                                        onTap: widget.onViewDetailsTap,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 5,horizontal: 8),
                                          decoration: BoxDecoration(
                                              border: Border.all(
                                                  color: AppColors.secondary),
                                              borderRadius:
                                                  BorderRadius.circular(4)),
                                          child: FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: Center(
                                              child: Text(
                                                'View details',
                                                textAlign: TextAlign.center,
                                                style: appTextTheme.headlineSmall
                                                    ?.copyWith(
                                                        color:
                                                            AppColors.greyColor2,
                                                        fontSize: kIsWeb ? 16 : 16.sp),
                                              ),
                                            ),
                                          ),
                                        ),
                                      )),
                                horizontalSpaceTiny,
                                Expanded(
                                    child: InkWell(
                                  splashColor: AppColors.thirdColor,
                                  onTap: widget.isLoading
                                      ? null
                                      : widget.onAddTaskTap,
                                  child: Container(
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 5,horizontal: 8),
                                    decoration: BoxDecoration(
                                        border: Border.all(
                                            color: AppColors.primary),
                                        color: widget.isLoading
                                            ? AppColors.primary.withOpacity(0.6)
                                            : AppColors.primary,
                                        borderRadius: BorderRadius.circular(4)),
                                    child: widget.isLoading
                                        ? const FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Center(
                                              child: SizedBox(
                                                height: 18,
                                                width: 18,
                                                child: CircularProgressIndicator(
                                                  color: Colors.white,
                                                  strokeWidth: 2,
                                                ),
                                              ),
                                            ),
                                        )
                                        : FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Center(
                                              child: Text(
                                                widget.service.type == "PACKAGE"
                                                    ? "Book Package"
                                                    : widget.service
                                                                .packageSubtype ==
                                                            "ENQUIRY"
                                                        ? "Enquire Now"
                                                        : "Add Task",
                                                textAlign: TextAlign.center,
                                                style: appTextTheme.headlineSmall
                                                    ?.copyWith(
                                                        color: Colors.white,
                                                        fontSize: kIsWeb ? 16 : 16.sp),
                                              ),
                                            ),
                                        ),
                                  ),
                                )),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                verticalSpaceRegular,
                const Divider(height: 0, color: AppColors.secondary),
                verticalSpaceRegular,
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: (widget.service.description ?? '')
                      .split('-')
                      .map((feature) {
                    if (feature.trim().isEmpty) return const SizedBox();
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '•  ',
                          style: appTextTheme.headlineSmall?.copyWith(
                            color: AppColors.greyColor2,
                            fontSize: kIsWeb ? 16 : 16.sp,
                            height: 1.2,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            feature.trim(),
                            style: appTextTheme.headlineSmall?.copyWith(
                              color: AppColors.secondary,
                              fontSize: kIsWeb ? 15 : 15.sp,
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
    switch (widget.service.membershipName) {
      case "GENERAL":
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
