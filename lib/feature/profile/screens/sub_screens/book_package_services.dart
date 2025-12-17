import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/provider/guest_login_provider.dart';
import 'package:bookmytask/core/widgets/common_model_sheet.dart';
import 'package:bookmytask/feature/task/providers/fetch_booking_confirmed.dart';
import 'package:bookmytask/feature/task/screens/sub_screen/task_details_screen.dart';
import 'package:bookmytask/feature/task/widgets/dynamic_questionnaire.dart';
import 'package:bookmytask/feature/task/widgets/service_card.dart';
import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:bookmytask/feature/cart/repository/cart_repository.dart';
import 'package:bookmytask/feature/cart/providers/fetch_cart_provider.dart';
import 'package:bookmytask/feature/cart/cart_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../../core/router/app_router.gr.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/text_theme.dart';
import '../../../../core/utility/design_utility.dart';
import '../../../../core/widgets/symmetric_padding.dart';
import '../../../../core/constants/paths.dart';
import '../../../task/providers/booking_notifier.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CategoryServiceListScreen extends ConsumerStatefulWidget {
  CategoryServiceListScreen(
      {required this.packageId,
      required this.packageBookingId,
      required this.categoryId,
      super.key});
  final int packageId;
  final int categoryId;
  final int packageBookingId;
  @override
  ConsumerState<CategoryServiceListScreen> createState() =>_CategoryServiceListScreenState();
}

class _CategoryServiceListScreenState
    extends ConsumerState<CategoryServiceListScreen> {
  final ValueNotifier<int?> _loadingServiceId = ValueNotifier<int?>(null);

  @override
  void dispose() {
    _loadingServiceId.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
    final servicesAsync = ref.watch(fetchAvailableServicesForPackageProvider((
      packageId: widget.packageId,
      categoryId: widget.categoryId,
      packageBookingId: widget.packageBookingId
    )));

    // For mobile devices, keep the original layout
    if (isMobile) {
      return _buildMobileLayout(servicesAsync);
    }

    // For web/desktop, use responsive layout
    return _buildWebLayout(servicesAsync, isTablet, isMobile);
  }

  Widget _buildMobileLayout(AsyncValue servicesAsync) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            verticalSpaceMedium,
            SymmetricPadding(
              horizontal: 16,
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 16,
                      color: AppColors.secondary,
                    ),
                  ),
                  horizontalSpaceTiny,
                  Text(
                    "Package Services",
                    style: appTextTheme.titleSmall,
                  ),
                ],
              ),
            ),
            verticalSpaceMedium,
            servicesAsync.when(
              data: (services) {
                if (services.isEmpty) {
                  return Expanded(
                      child: Center(
                          child: Text(
                    'No services found',
                    style: appTextTheme.labelMedium
                        ?.copyWith(color: AppColors.primary),
                  )));
                }
                return Expanded(
                  child: ListView.separated(
                    itemCount: services.length,
                    itemBuilder: (context, index) {
                      final service = services[index];
                      return ValueListenableBuilder<int?>(
                        valueListenable: _loadingServiceId,
                        builder: (context, loadingId, _) {
                          return CategoryServiceCard(
                            isLoading: loadingId == service.id,
                            onViewDetailsTap: () {
                              ref.read(bookingProvider.notifier).reset();
                              showModalBottomSheet(
                                context: context,
                                isScrollControlled: true,
                                backgroundColor: Colors.transparent,
                                builder: (context) => TaskDetailsScreen(
                                  service: service,
                                  packageId: widget.packageId,
                                  packageBookingId: widget.packageBookingId,
                                  isPackageServiceBooking: true,
                                ),
                              );
                            },
                            onAddTaskTap: () async {
                              if (service.pricingType == "QUESTION_BASED") {
                                ref.read(bookingProvider.notifier).reset();
                                showModalBottomSheet(
                                  context: context,
                                  isScrollControlled: true,
                                  backgroundColor: Colors.transparent,
                                  builder: (context) => CommonBottomSheet(
                                    child: DynamicQuestionnaireWidget(
                                      service: service,
                                      serviceName: service.name ?? '-',
                                      serviceId: service.id ?? -999,
                                      packageId: widget.packageId,
                                      packageBookingId: widget.packageBookingId,
                                    ),
                                  ),
                                );
                              } else {
                                // For DIRECT pricing services, add to cart directly
                                _addServiceToCart(service, context);
                              }
                            },
                            service: service,
                          );
                        },
                      );
                    },
                    separatorBuilder: (BuildContext context, int index) {
                      return verticalSpaceRegular;
                    },
                  ),
                );
              },
              loading: () => const Expanded(
                  child: Center(child: CircularProgressIndicator())),
              error: (error, stackTrace) {
                return Expanded(
                  child: Center(
                    child: Text('Error:::::: ${error.toString()}'),
                  ),
                );
              },
            )
          ],
        ),
      ),
    );
  }

  Widget _buildWebLayout(
      AsyncValue servicesAsync, bool isTablet, bool isMobile) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isMobile
                ? 16
                : isTablet
                    ? 32
                    : 121,
            vertical: 24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildWebHeader(),
              verticalSpaceMediumLarge,
              if (isMobile) ...[
                // Mobile: Banner above service list
                Container(
                  height: 180,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    image: const DecorationImage(
                      fit: BoxFit.cover,
                      image: AssetImage(AppPaths.carPersonIcon),
                    ),
                  ),
                ),
                verticalSpaceMedium,
                Expanded(
                  child: servicesAsync.when(
                    data: (services) {
                      if (services.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.search_off,
                                size: 64,
                                color: Colors.grey[400],
                              ),
                              verticalSpaceRegular,
                              Text(
                                'No services found',
                                style: appTextTheme.titleMedium?.copyWith(
                                  color: Colors.grey[600],
                                ),
                              ),
                              verticalSpaceTiny,
                              Text(
                                'No services are available for this category',
                                style: appTextTheme.bodyMedium?.copyWith(
                                  color: Colors.grey[500],
                                ),
                              ),
                            ],
                          ),
                        );
                      }
                      return ListView.separated(
                        itemCount: services.length,
                        itemBuilder: (context, index) {
                          final service = services[index];
                          return _buildServiceCardWithTitle(service);
                        },
                        separatorBuilder: (context, index) =>
                            verticalSpaceMedium,
                      );
                    },
                    loading: () => const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    ),
                    error: (error, stackTrace) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.error_outline,
                              size: 64,
                              color: Colors.red[300],
                            ),
                            verticalSpaceRegular,
                            Text(
                              'Error loading services',
                              style: appTextTheme.titleMedium?.copyWith(
                                color: Colors.red[600],
                              ),
                            ),
                            verticalSpaceTiny,
                            Text(
                              error.toString(),
                              style: appTextTheme.bodyMedium?.copyWith(
                                color: Colors.red[500],
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ] else ...[
                // Tablet/Desktop: Side by side
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Left: Service List
                      Expanded(
                        flex: isTablet ? 3 : 2,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: servicesAsync.when(
                                data: (services) {
                                  if (services.isEmpty) {
                                    return Center(
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.search_off,
                                            size: 64,
                                            color: Colors.grey[400],
                                          ),
                                          verticalSpaceRegular,
                                          Text(
                                            'No services found',
                                            style: appTextTheme.titleMedium
                                                ?.copyWith(
                                              color: Colors.grey[600],
                                            ),
                                          ),
                                          verticalSpaceTiny,
                                          Text(
                                            'No services are available for this category',
                                            style: appTextTheme.bodyMedium
                                                ?.copyWith(
                                              color: Colors.grey[500],
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }
                                  return ListView.separated(
                                    itemCount: services.length,
                                    itemBuilder: (context, index) {
                                      final service = services[index];
                                      return _buildServiceCardWithTitle(
                                          service);
                                    },
                                    separatorBuilder: (context, index) =>
                                        verticalSpaceMedium,
                                  );
                                },
                                loading: () => const Center(
                                  child: CircularProgressIndicator(
                                    color: AppColors.primary,
                                  ),
                                ),
                                error: (error, stackTrace) {
                                  return Center(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.error_outline,
                                          size: 64,
                                          color: Colors.red[300],
                                        ),
                                        verticalSpaceRegular,
                                        Text(
                                          'Error loading services',
                                          style: appTextTheme.titleMedium
                                              ?.copyWith(
                                            color: Colors.red[600],
                                          ),
                                        ),
                                        verticalSpaceTiny,
                                        Text(
                                          error.toString(),
                                          style:
                                              appTextTheme.bodyMedium?.copyWith(
                                            color: Colors.red[500],
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: isTablet ? 32 : 48),
                      // Right: Side Banner
                      Expanded(
                        flex: isTablet ? 2 : 2,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              height: isTablet ? 150 : 307,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                image: const DecorationImage(
                                  fit: BoxFit.cover,
                                  image: AssetImage(AppPaths.carPersonIcon),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWebHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            InkWell(
              onTap: () => Navigator.pop(context),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F5F5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 20,
                  color: AppColors.secondary,
                ),
              ),
            ),
            horizontalSpaceRegular,
            Text(
              "Book Package Services",
              style: appTextTheme.titleLarge?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        verticalSpaceMedium,
        Text(
          "Select services from your package",
          style: appTextTheme.bodyMedium?.copyWith(
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildServiceCardWithTitle(ServiceModel service) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (service.discountValue != null && service.discountValue != 0) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration:
                _getBoxDecorationByMembership(service.membershipName ?? ""),
            child: Text(
              service.discountType == "FLAT"
                  ? 'Flat ${service.discountValue ?? 0}% off'
                  : '${service.discountValue ?? 0}% Savings',
              style: appTextTheme.titleSmall?.copyWith(
                fontSize: kIsWeb ? 15 : 15.sp,
                color: service.membershipName == "GENERAL"
                    ? Colors.white
                    : AppColors.primary,
              ),
            ),
          ),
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
                      style: appTextTheme.bodyMedium?.copyWith(
                        color: AppColors.primary,
                        fontSize: kIsWeb ? 18 : 18.sp,
                      ),
                    ),
                    if (service.categories != null &&
                        service.categories!.isNotEmpty) ...[
                      verticalSpaceTiny,
                      Text(
                        service.categories!.join(' / '),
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
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(5),
                      image: const DecorationImage(
                        fit: BoxFit.cover,
                        image: AssetImage(AppPaths.carPersonIcon),
                      ),
                    ),
                  ),
                  horizontalSpaceRegular,
                  Expanded(
                    child: Column(
                      children: [
                        _buildServicePoint(service.description),
                        verticalSpaceSmall,
                        Align(
                          alignment: Alignment.bottomRight,
                          child: InkWell(
                            onTap: () {
                              ref.read(bookingProvider.notifier).reset();
                              showDialog(
                                context: context,
                                builder: (context) => Dialog(
                                  child: Container(
                                    width:
                                        MediaQuery.of(context).size.width * 0.4,
                                    height: MediaQuery.of(context).size.height *
                                        0.7,
                                    child: TaskDetailsScreen(
                                      service: service,
                                      packageId: widget.packageId,
                                      packageBookingId: widget.packageBookingId,
                                      isPackageServiceBooking: true,
                                    ),
                                  ),
                                ),
                              );
                            },
                            child: Text(
                              "View details",
                              style: appTextTheme.titleSmall?.copyWith(
                                fontSize: kIsWeb ? 14 : 14.sp,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        )
                      ],
                    ),
                  ),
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
                      ? _buildDirectPrice(service)
                      : _buildStartingPrice(service),
                  InkWell(
                    onTap: () async {
                      if (service.pricingType == "QUESTION_BASED") {
                        ref.read(bookingProvider.notifier).reset();
                        showDialog(
                          context: context,
                          builder: (context) => CommonWebModalSheet(
                            child: IntrinsicWidth(
                              child: IntrinsicHeight(
                                child: DynamicQuestionnaireWidget(
                                  service: service,
                                  serviceName: service.name ?? '-',
                                  serviceId: service.id ?? -999,
                                  packageId: widget.packageId,
                                  packageBookingId: widget.packageBookingId,
                                ),
                              ),
                            ),
                          ),
                        );
                      } else {
                        // For DIRECT pricing services, add to cart directly
                        _addServiceToCart(service, context);
                      }
                    },
                    child: ValueListenableBuilder<int?>(
                      valueListenable: _loadingServiceId,
                      builder: (context, loadingId, _) {
                        final isLoading = loadingId == service.id;
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2.0,
                                  ),
                                )
                              : Text(
                                  "Book Now",
                                  style: appTextTheme.labelMedium?.copyWith(
                                    color: Colors.white,
                                  ),
                                ),
                        );
                      },
                    ),
                  )
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDirectPrice(ServiceModel service) {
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
          ),
          TextSpan(
            text: service.unitType != null && service.unitQuantity != null
                ? " / ${service.unitQuantity} ${service.unitQuantity == 1 ? service.unitType!.toLowerCase().replaceAll(RegExp(r's$'), '') : service.unitType!.toLowerCase()}"
                : "",
          )
        ],
      ),
    );
  }

  Widget _buildStartingPrice(ServiceModel service) {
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

  Widget _buildServicePoint(String? serviceDescription) {
    if (serviceDescription == null || serviceDescription.isEmpty) {
      return const SizedBox.shrink();
    }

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
      points = [serviceDescription];
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: points.map((point) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 6),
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

  BoxDecoration _getBoxDecorationByMembership(String membershipName) {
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
          borderRadius: BorderRadius.circular(8),
        );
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
          borderRadius: BorderRadius.circular(8),
        );
      default:
        return BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(8),
        );
    }
  }

  /// Add service to cart for package service booking
  Future<void> _addServiceToCart(ServiceModel service, BuildContext context) async {
    try {
      if (service.id == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Service ID is missing'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // Set loading state
      _loadingServiceId.value = service.id;

      // Call addPackageServiceToCart with the required parameters
      final result = await ref.read(cartRepositoryProvider).addPackageServiceToCart(
        packageId: widget.packageId,
        packageBookingId: widget.packageBookingId,
        packageServiceId: service.id,
        selectedServiceOptionId: null, // For DIRECT pricing, no option needed
        addons: null, // Addons can be added later if needed
      );

      result.fold(
        (failure) {
          _loadingServiceId.value = null; // Clear loading state
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Error: ${failure.message ?? "Failed to add to cart"}'),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        (success) {
          _loadingServiceId.value = null; // Clear loading state
          // Invalidate cart to refresh
          ref.invalidate(fetchCartProvider);
          if (context.mounted) {
            // Navigate to cart screen
            context.router.push(const CartScreenRoute());
          }
        },
      );
    } catch (e) {
      _loadingServiceId.value = null; // Clear loading state on error
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
