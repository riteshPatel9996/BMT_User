import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/provider/guest_login_provider.dart';
import 'package:bookmytask/feature/cart/providers/cart_notifier.dart';
import 'package:bookmytask/feature/enquiry/enquiry_widget.dart';
import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:bookmytask/feature/task/screens/web/web_task_details_page.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ServiceCardWithTitle extends ConsumerStatefulWidget {
  const ServiceCardWithTitle(
      {super.key, required this.service, required this.categoryId});
  final ServiceModel service;
  final int categoryId;

  @override
  ConsumerState<ServiceCardWithTitle> createState() => _ServiceCardWithTitleState();
}

class _ServiceCardWithTitleState extends ConsumerState<ServiceCardWithTitle> {
  final ValueNotifier<bool> _isLoading = ValueNotifier<bool>(false);

  @override
  void dispose() {
    _isLoading.dispose();
    super.dispose();
  }

  void addServiceToCart(ServiceModel service, BuildContext context) async {
    if (service.id == null) return;

    try {
      _isLoading.value = true;

      // Check if service needs dynamic questionnaire
      bool needsDynamicQuestions = (service.pricingType == "QUESTION_BASED" ||
          (service.type == "PACKAGE" &&
              service.packageSubtype == "LINKED_TO_SERVICE"));

      if (needsDynamicQuestions) {
        // Show questionnaire with isFromHome: false
        ref
            .read(cartNotifierProvider.notifier)
            .showDynamicQuestionnaireFromCategory(
              service: service,
              context: context,
              packageId: service.type == "PACKAGE" ? service.id : null,
            );
      } else {
        // No questions, add to cart directly
        await ref.read(cartNotifierProvider.notifier).addToCart(
              service: service,
              context: context,
              packageId: service.type == "PACKAGE" ? service.id : null,
              packageBookingId: null,
              isPackageServiceBooking: false,
              isFromTaskDetails: false,
              isFromHome: false,
            );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to add service: $e')),
        );
      }
    } finally {
      if (mounted) {
        _isLoading.value = false;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.service.discountValue != null && widget.service.discountValue != 0) ...[
          Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration:
                  getBoxDecorationByMembership(widget.service.membershipName ?? ""),
              child: Text(
                widget.service.discountType == "FLAT"
                    ? 'Flat ${widget.service.discountValue ?? 0}% off'
                    : '${widget.service.discountValue ?? 0}% Savings',
                style: appTextTheme.titleSmall?.copyWith(
                    fontSize: kIsWeb ? 15 : 15.sp,
                    color: widget.service.membershipName == "GENERAL"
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
              if (widget.service.discountValue != null && widget.service.discountValue != 0)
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
                      widget.service.name ?? "",
                      style: appTextTheme.bodyMedium
                          ?.copyWith(color: AppColors.primary, fontSize: kIsWeb ? 18 : 18.sp),
                    ),
                    if (widget.service.categories != null &&
                        widget.service.categories!.isNotEmpty &&
                        widget.service.type == "PACKAGE") ...[
                      verticalSpaceTiny,
                      Text(
                        widget.service.categories!.join(' / '),
                        style: appTextTheme.displaySmall?.copyWith(
                          fontSize: kIsWeb ? 10 : 10.sp,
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
                      _buildServicePoint(widget.service.description),
                      verticalSpaceSmall,
                      widget.service.type == "PACKAGE"
                          ? const SizedBox.shrink()
                          : Align(
                              alignment: Alignment.bottomRight,
                              child: InkWell(
                                onTap: () {
                                  showDialog(
                                      context: context,
                                      builder: (context) {
                                        return WebTaskDetailsPage(
                                            service: widget.service,
                                            categoryId: widget.categoryId);
                                      });
                                },
                                child: Text(
                                  "View details",
                                  style: appTextTheme.titleSmall?.copyWith(
                                      fontSize: kIsWeb ? 14 : 14.sp,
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
                  widget.service.pricingType == "DIRECT"
                      ? buildDirectPrice(widget.service)
                      : buildStartingPrice(widget.service),
                  Row(
                    children: [
                      ValueListenableBuilder<bool>(
                        valueListenable: _isLoading,
                        builder: (context, isLoading, _) {
                          return InkWell(
                            onTap: isLoading
                                ? null
                                : () async {
                                    if (!AuthGuard.requireAuth(context, ref)) {
                                      return;
                                    }
                                    if (widget.service.packageSubtype == 'ENQUIRY') {
                                      await enquireNow(
                                        context,
                                        ref,
                                        serviceId: widget.service.id ?? 0,
                                        serviceName: widget.service.name ?? '',
                                        serviceDescription: widget.service.description ?? '',
                                        flowId: widget.service.flowId ?? 0,
                                      );
                                    } else {
                                      addServiceToCart(widget.service, context);
                                    }
                                  },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 10),
                              decoration: BoxDecoration(
                                  color: isLoading ? Colors.grey : AppColors.primary,
                                  borderRadius: BorderRadius.circular(8)),
                              child: isLoading
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Text(
                                      widget.service.type == "PACKAGE"
                                          ? "Book Package"
                                          : widget.service.packageSubtype == "ENQUIRY"
                                              ? "Enquire Now"
                                              : "Add task",
                                      style: appTextTheme.labelMedium?.copyWith(
                                        color: Colors.white,
                                      ),
                                    ),
                            ),
                          );
                        },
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
                fontSize: kIsWeb ? 14 : 14.sp,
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
