import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/paths.dart';
import '../../../core/provider/guest_login_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utility/design_utility.dart';
import '../../task/models/service_model.dart';
import '../../task/screens/sub_screen/task_details_screen.dart';

class ShowServiceDetail extends ConsumerWidget {
  const ShowServiceDetail({required this.service, super.key});
  final ServiceModel service;

  @override
  Widget build(BuildContext context, WidgetRef ref) {

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Discount banner - full width
        // if (effectiveDiscountValue != null && effectiveDiscountValue != 0)
        //   Container(
        //     width: double.infinity,
        //     padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        //     decoration: _getBoxDecorationByMembership(service),
        //     child: Text(
        //       effectiveDiscountType == "FLAT"
        //           ? 'Flat ${effectiveDiscountValue} off'
        //           : 'Flat ${effectiveDiscountValue}% off',
        //       style: appTextTheme.titleSmall?.copyWith(
        //         fontSize: 15,
        //         color: service.membershipName == "GENERAL"
        //             ? Colors.white
        //             : AppColors.primary,
        //       ),
        //     ),
        //   ),
        // if (effectiveDiscountValue != null && effectiveDiscountValue != 0)
        //   verticalSpaceSmall,
        // Service name
        Text(
          service.name ?? 'Service',
          style: appTextTheme.bodyMedium
              ?.copyWith(fontSize: 18, color: AppColors.primary),
        ),
        if (service.categories != null && service.categories!.isNotEmpty) ...[
          Text(
            service.categories!.join(' / '),
            style: appTextTheme.headlineSmall?.copyWith(
              fontSize: 12,
              color: AppColors.secondary,
            ),
          ),
        ],
        verticalSpaceSmall,
        servicePrice(service),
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
                child: service.imageUrl != null && service.imageUrl!.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: service.imageUrl!,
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
                children: (service.description ?? '')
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
                          fontSize: 16,
                          height: 1.2,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          feature.trim(),
                          style: appTextTheme.headlineSmall?.copyWith(
                            color: AppColors.secondary,
                            fontSize: 15,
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
            if (AuthGuard.requireAuth(context, ref)) {
              Navigator.pop(context);
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (context) => TaskDetailsScreen(
                  service: service,
                ),
              );
            }
          },
          child: Align(
              alignment: Alignment.topRight,
              child: Text(
                "View details",
                style: appTextTheme.headlineSmall
                    ?.copyWith(color: AppColors.primary),
              )),
        )
      ],
    );
  }

  BoxDecoration _getBoxDecorationByMembership(ServiceModel service) {
    switch (service.membershipName) {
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
          style: appTextTheme.headlineSmall,
          children: [
            if (service.discountValue != null &&
                service.discountValue != 0) ...[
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
        style: appTextTheme.headlineSmall,
      );
    }
  }
}
