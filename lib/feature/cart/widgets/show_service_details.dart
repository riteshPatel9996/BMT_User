import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/paths.dart';
import '../../../core/provider/guest_login_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utility/design_utility.dart';
import '../../task/models/service_model.dart';
import '../../task/screens/sub_screen/task_details_screen.dart';
import '../../task/screens/web/web_task_details_page.dart';

class ShowServiceDetail extends ConsumerStatefulWidget {
  const ShowServiceDetail({required this.service, super.key});
  final ServiceModel service;

  @override
  ConsumerState<ShowServiceDetail> createState() => _ShowServiceDetailState();
}

class _ShowServiceDetailState extends ConsumerState<ShowServiceDetail> {
  late final ValueNotifier<bool> isLoadingNav;

  @override
  void initState() {
    super.initState();
    isLoadingNav = ValueNotifier<bool>(false);
  }

  @override
  void dispose() {
    isLoadingNav.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shouldShowDiscount = widget.service.discountValue != null &&
        widget.service.discountValue != 0 &&
        widget.service.discountType != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (shouldShowDiscount)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: _getBoxDecorationByMembership(widget.service),
                    child: Text(
                      widget.service.discountType == "FLAT"
                          ? 'Flat ${widget.service.discountValue} off'
                          : '${widget.service.discountValue}% off',
                      style: appTextTheme.titleSmall?.copyWith(
                        fontSize: kIsWeb ? 15 : 15.sp,
                        color: widget.service.membershipTypeForDiscount == "GENERAL"
                            ? Colors.white
                            : AppColors.primary,
                      ),
                    ),
                  ),
                if (shouldShowDiscount) verticalSpaceSmall,
                Text(
                  widget.service.name ?? 'Service',
                  style: appTextTheme.bodyMedium
                      ?.copyWith(fontSize: kIsWeb ? 18 : 18.sp, color: AppColors.primary),
                ),
                if (widget.service.categoryNames != null &&
                    widget.service.categoryNames!.isNotEmpty) ...[
                  Text(
                    widget.service.categoryNames!.join(' / '),
                    style: appTextTheme.headlineSmall?.copyWith(
                      fontSize: kIsWeb ? 14 : 14.sp,
                      color: AppColors.secondary,
                    ),
                  ),
                ],
                verticalSpaceSmall,
                servicePrice(widget.service),
              ],
            ),
            kIsWeb ? const SizedBox.shrink() : InkWell(
              onTap: () {
                Navigator.pop(context);
              },
              child: const Icon(
                Icons.cancel,
                color: AppColors.secondary,
                size: 30,
              ),
            ),
          ],
        ),
        verticalSpaceMedium,
        const Divider(height: 1, color: AppColors.secondary),
        verticalSpaceMedium,
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.secondary),
                borderRadius: BorderRadius.circular(8),
                color: Colors.grey[200],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: widget.service.imageUrl != null && widget.service.imageUrl!.isNotEmpty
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
                        errorWidget: (context, url, error) => Image.asset(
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
                children: (widget.service.description ?? '').split('-').map((feature) {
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
            ),
          ],
        ),
        verticalSpaceSmall,
        InkWell(
          onTap: () {
            isLoadingNav.value = true;
            if (AuthGuard.requireAuth(context, ref)) {
              if (kIsWeb) {
                showDialog(
                  context: context,
                  builder: (context) => WebTaskDetailsPage(
                    service: widget.service,
                  ),
                );
              } else {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (context) => TaskDetailsScreen(
                    service: widget.service,
                  ),
                );
              }
            }
            isLoadingNav.value = false;
          },
          child: Align(
              alignment: Alignment.topRight,
              child: ValueListenableBuilder<bool>(
                  valueListenable: isLoadingNav,
                  builder: (context, isLoading, _) {
                    return isLoading
                        ? const CircularProgressIndicator()
                        : Text(
                            "View details",
                            style: appTextTheme.headlineSmall
                                ?.copyWith(color: AppColors.primary),
                          );
                  })),
        )
      ],
    );
  }

  BoxDecoration _getBoxDecorationByMembership(ServiceModel service) {
    final membershipType =
        service.membershipTypeForDiscount ?? service.membershipName;

    switch (membershipType) {
      case "GENERAL":
        return const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF61007D),
              Color(0xFFB000E3),
            ],
          ),
          color: AppColors.primary,
          borderRadius: BorderRadius.all(Radius.circular(8)),
        );
      case "Club Members":
        return const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0XFFFFBB00),
              Color(0XFFFF9800),
            ],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.all(Radius.circular(8)),
        );
      case "Enterprise Solutions":
        return const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF61007D),
              Color(0xFFB000E3),
            ],
          ),
          color: AppColors.greyColor2,
          borderRadius: BorderRadius.all(Radius.circular(8)),
        );
      default:
        return const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF61007D),
              Color(0xFFB000E3),
            ],
          ),
          borderRadius: BorderRadius.all(Radius.circular(8)),
        );
    }
  }

  Widget servicePrice(ServiceModel service) {
    if (service.pricingType == "DIRECT") {
      return RichText(
        text: TextSpan(
          style: appTextTheme.headlineSmall?.copyWith(fontSize: kIsWeb ? 16 : 16.sp),
          children: [
            if (service.discountValue != null &&
                service.discountValue != 0) ...[
              TextSpan(
                text: '₹${service.price ?? 0}',
                style: appTextTheme.headlineSmall?.copyWith(
                  fontSize: kIsWeb ? 16 : 16.sp,
                  color: const Color(0xffCACACA),
                  decoration: TextDecoration.lineThrough,
                ),
              ),
              const TextSpan(text: ' '),
            ],
            TextSpan(
              text: '₹${service.finalPrice?.toStringAsFixed(2) ?? 0}',
            ),
            if (service.unitType != null && service.unitQuantity != null)
              TextSpan(
                text:
                    " / ${service.unitQuantity} ${service.unitQuantity == 1 ? service.unitType!.toLowerCase().replaceAll(RegExp(r's$'), '') : service.unitType!.toLowerCase()}",
              ),
          ],
        ),
      );
    } else {
      return Text(
        'Starting from ₹${service.startingPrice ?? 0}',
        style: appTextTheme.headlineSmall?.copyWith(fontSize: kIsWeb ? 16 : 16.sp),
      );
    }
  }
}
