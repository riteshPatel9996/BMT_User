import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/provider/check_device_provider.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/enquiry/enquiry_widget.dart';
import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:bookmytask/feature/task/screens/web/web_task_details_page.dart';
import 'package:bookmytask/feature/task/service/task_service.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:responsive_framework/responsive_framework.dart';

class ServiceCardWithTitle extends ConsumerWidget {
  const ServiceCardWithTitle(
      {super.key, required this.service, required this.categoryId});
  final ServiceModel service;
  final int categoryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
    final isMobileDevice = ref.watch(checkDeviceProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (service.discountValue != null && service.discountValue != 0) ...[
          Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration:
                  getBoxDecorationByMembership(service.membershipName ?? ""),
              child: Text(
                service.discountType == "FLAT"
                    ? 'Flat ${service.discountValue ?? 0}% off'
                    : '${service.discountValue ?? 0}% Savings',
                style: appTextTheme.titleSmall?.copyWith(
                    fontSize: 15,
                    color: service.membershipName == "GENERAL"
                        ? Colors.white
                        : AppColors.primary),
              )),
          verticalSpaceRegular,
        ],
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xffCACACA)),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (service.discountValue != null && service.discountValue != 0)
                verticalSpaceRegular,
              Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xffF2F2F2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      service.name ?? "",
                      style: appTextTheme.bodyMedium
                          ?.copyWith(color: AppColors.primary, fontSize: 18),
                    ),
                    if (service.categories != null &&
                        service.categories!.isNotEmpty) ...[
                      verticalSpaceTiny,
                      Text(
                        service.categories!.join(' / '),
                        style: appTextTheme.displaySmall?.copyWith(
                          fontSize: 10,
                          color: AppColors.secondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              verticalSpaceRegular,
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 112,
                    height: 112,
                    decoration:
                        BoxDecoration(borderRadius: BorderRadius.circular(5)),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(5),
                      child: service.imageUrl != null &&
                              service.imageUrl!.isNotEmpty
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
                  horizontalSpaceRegular,
                  Expanded(
                      child: Column(
                    children: [
                      _buildServicePoint(service.description),
                      verticalSpaceSmall,
                      service.type == "PACKAGE"
                          ? const SizedBox.shrink()
                          : Align(
                              alignment: Alignment.bottomRight,
                              child: InkWell(
                                onTap: () {
                                  showDialog(
                                      context: context,
                                      builder: (context) {
                                        return WebTaskDetailsPage(
                                            service: service,
                                            categoryId: categoryId);
                                      });
                                },
                                child: Text(
                                  "View details",
                                  style: appTextTheme.titleSmall?.copyWith(
                                      fontSize: 14,
                                      decoration: TextDecoration.underline),
                                ),
                              ),
                            )
                    ],
                  )),
                ],
              ),
              verticalSpaceRegular,
              const Divider(
                height: 0,
                color: AppColors.secondary,
              ),
              verticalSpaceRegular,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  service.pricingType == "DIRECT"
                      ? buildDirectPrice(service)
                      : buildStartingPrice(service),
                  Row(
                    children: [
                      InkWell(
                        onTap: () async {
                          if (service.packageSubtype == 'ENQUIRY') {
                            await enquireNow(
                              context,
                              ref,
                              serviceId: service.id ?? 0,
                              serviceName: service.name ?? '',
                              serviceDescription: service.description ?? '',
                              flowId: service.flowId ?? 0,
                            );
                          } else {
                            // ref
                            //     .read(taskServiceProvider)
                            //     .addTask(service, categoryId, context, ref);
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(8)),
                          child: Text(
                            service.type == "PACKAGE"
                                ? "Book Package"
                                : service.packageSubtype == "ENQUIRY"
                                    ? "Enquire Now"
                                    : "Add task",
                            style: appTextTheme.labelMedium?.copyWith(
                              color: Colors.white,
                            ),
                          ),
                        ),
                      )
                    ],
                  )
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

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
            text: '₹${service.finalPrice?.toStringAsFixed(2)}',
            style: appTextTheme.bodyMedium?.copyWith(
              color: AppColors.primary,
            )),
        // Duration part
        TextSpan(
            text: service.unitType != null && service.unitQuantity != null
                ? " / ${service.unitQuantity} ${service.unitQuantity == 1 ? service.unitType!.toLowerCase().replaceAll(RegExp(r's$'), '') : service.unitType!.toLowerCase()}"
                : "",
            style: appTextTheme.bodyMedium?.copyWith(
              color: AppColors.primary,
            ))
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
            style: appTextTheme.bodyMedium?.copyWith(
              color: AppColors.primary,
            )),
        // Duration part
      ],
    ),
  );
}

Widget _buildServicePoint(String? serviceDescription) {
  if (serviceDescription == null || serviceDescription.isEmpty) {
    return const SizedBox.shrink();
  }

  // Split by common delimiters like '-', '•', or newlines
  List<String> points = [];
  if (serviceDescription.contains('-')) {
    points = serviceDescription
        .split('-')
        .where((point) => point.trim().isNotEmpty)
        .toList();
  } else if (serviceDescription.contains('•')) {
    points = serviceDescription
        .split('•')
        .where((point) => point.trim().isNotEmpty)
        .toList();
  } else if (serviceDescription.contains('\n')) {
    points = serviceDescription
        .split('\n')
        .where((point) => point.trim().isNotEmpty)
        .toList();
  } else {
    // If no delimiters found, treat the whole description as a single point
    points = [serviceDescription];
  }

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: points.map((point) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 6), // align bullet vertically
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.secondary,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: SelectableText(
              point.trim(),
              style: appTextTheme.headlineSmall?.copyWith(
                fontSize: 14,
                color: AppColors.secondary,
              ),
            ),
          ),
        ],
      );
    }).toList(),
  );
}

getBoxDecorationByMembership(String membershipName) {
  switch (membershipName) {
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
