import 'package:bookmytask/core/utility/app_utiles.dart';
import 'package:bookmytask/feature/cart/addons/model/addon_model.dart';
import 'package:bookmytask/feature/profile/screens/sub_screens/your_booking_and_plan/plan_details.dart';
import 'package:bookmytask/feature/profile/screens/sub_screens/your_booking_and_plan/plan_details_web.dart';
import 'package:bookmytask/feature/profile/widgets/sub_widgets/progress_bar_indicator.dart';
import 'package:bookmytask/feature/profile/widgets/sub_widgets/rating_section_widget.dart';
import 'package:bookmytask/feature/profile/widgets/sub_widgets/select_category_service_sheet.dart';
import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:bookmytask/feature/task/models/user_package.dart';
import 'package:bookmytask/feature/task/models/cart_item.dart';
import 'package:bookmytask/feature/task/providers/cart_provider.dart';
import 'package:bookmytask/feature/task/repositories/task_repository.dart';
import 'package:bookmytask/feature/task/service/task_service.dart';
import 'package:bookmytask/feature/task/screens/cart_screen.dart';
import 'package:bookmytask/core/widgets/common_model_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utility/design_utility.dart';
import '../../cart/addons/addon_screen.dart';
import '../../cart/cart_screen.dart';
import '../model/rating_model.dart';

class PlanBookingCard extends ConsumerStatefulWidget {
  const PlanBookingCard({required this.planBooking, super.key});
  final UserPackage planBooking;

  @override
  ConsumerState<PlanBookingCard> createState() => _PlanBookingCardState();
}

class _PlanBookingCardState extends ConsumerState<PlanBookingCard> {
  final ValueNotifier<bool> _isLoadingNotifier = ValueNotifier<bool>(false);

  @override
  void dispose() {
    _isLoadingNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDesktopView = ResponsiveBreakpoints.of(context).largerThan(TABLET);
    final double displayRating =
        (widget.planBooking.ratings?.rating ?? 0).toDouble();

    return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE0E0E0)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _buildHeader(isDesktopView),
          verticalSpaceRegular,
          const Divider(height: 0, color: Color(0xffCACACA)),
          verticalSpaceRegular,
          _buildPlanDetails(isDesktopView, displayRating),
        ]));
  }

  Widget _buildHeader(bool isDesktopView) {
    if (isDesktopView) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Text(
            'Booking #${widget.planBooking.id}',
            style: appTextTheme.bodyMedium?.copyWith(
              color: AppColors.primary,
            ),
          ),
          horizontalSpaceRegular,
          Text(
            "| ${AppUtils.simpleFormatDate(widget.planBooking.createdAt)}",
            style: appTextTheme.labelMedium?.copyWith(
              color: const Color(0xFF6A6A6A),
            ),
          ),
          const Spacer(),
          Text(
            '₹${widget.planBooking.pricingBreakdown?.total}',
            style: appTextTheme.labelMedium
                ?.copyWith(color: const Color(0XFF6A6A6A)),
          ),
        ],
      );
    } else {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Booking #${widget.planBooking.id}',
                style: appTextTheme.bodyMedium?.copyWith(
                  color: AppColors.primary,
                ),
              ),
              Text(
                AppUtils.simpleFormatDate(widget.planBooking.createdAt),
                style: appTextTheme.labelMedium?.copyWith(
                  color: const Color(0xFF6A6A6A),
                ),
              ),
            ],
          ),
          verticalSpaceRegular,
          Text(
            '₹${widget.planBooking.pricingBreakdown?.total}',
            style: appTextTheme.headlineSmall
                ?.copyWith(color: const Color(0XFF6A6A6A)),
          ),
        ],
      );
    }
  }

  Widget _buildPlanDetails(bool isDesktopView, double displayRating) {
    final expiryDate = widget.planBooking.expiryAt;
    final isExpired = expiryDate != null && expiryDate.isBefore(DateTime.now());
    final isCompleted =
        (widget.planBooking.primaryTotal == widget.planBooking.primaryUsed) ||
            (widget.planBooking.secondaryTotal != null &&
                widget.planBooking.secondaryUsed != null &&
                widget.planBooking.secondaryTotal ==
                    widget.planBooking.secondaryUsed);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.planBooking.package?.name ?? 'Package',
          style: appTextTheme.bodyMedium?.copyWith(
            color: AppColors.primary,
          ),
        ),
        isDesktopView ? verticalSpaceTiny : verticalSpaceRegular,
        _buildCategoryAndValidity(isDesktopView, isExpired, isCompleted),
        verticalSpaceRegular,
        if (!isExpired && !isCompleted) ...[
          ProgressIndicatorBar(
            isDesktop: isDesktopView,
            primaryTotal: widget.planBooking.primaryTotal!,
            primaryUnit: widget.planBooking.primaryUnit!,
            primaryUsed: widget.planBooking.primaryUsed!,
            secondaryTotal: widget.planBooking.secondaryTotal,
            secondaryUnit: widget.planBooking.secondaryUnit,
            secondaryUsed: widget.planBooking.secondaryUsed,
            date: widget.planBooking.expiryAt ?? DateTime.now(),
          ),
          verticalSpaceRegular,
        ],
        if (!isDesktopView && isCompleted) ...[
          const Divider(height: 0, color: Color(0xffCACACA)),
          _buildRatingSection(displayRating, false),
        ],
        const Divider(height: 0, color: Color(0xffCACACA)),
        verticalSpaceRegular,
        isDesktopView
            ? Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  isCompleted
                      ? _buildRatingSection(displayRating, true)
                      : const SizedBox.shrink(),
                  _buildActionButtons(isDesktopView, isExpired, isCompleted)
                ],
              )
            : _buildActionButtons(false, isExpired, isCompleted)
      ],
    );
  }

  Widget _buildCategoryAndValidity(
      bool isDesktopView, bool isExpired, bool isCompleted) {
    final expiryDate = widget.planBooking.expiryAt;

    if (isDesktopView) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            widget.planBooking.package?.servingCategories?.map((cat) => cat.name).where((name) => name != null).join(' / ') ?? '',
            style: appTextTheme.headlineSmall?.copyWith(
              color: const Color(0xFF6A6A6A),
            ),
          ),
          if (isExpired || isCompleted) ...[
            Text(
              "You saved ₹xxxx with this package!",
              style: appTextTheme.bodyMedium?.copyWith(
                color: AppColors.primary,
              ),
            ),
          ],
          Text(
            isExpired
                ? "Expired on ${AppUtils.simpleFormatDateWithYear(expiryDate)}"
                : isCompleted
                    ? "Completed on ${AppUtils.simpleFormatDateWithYear(expiryDate)}"
                    : "Valid until ${AppUtils.simpleFormatDateWithYear(expiryDate)}",
            style: appTextTheme.headlineSmall?.copyWith(
              fontSize: 16,
              color: isCompleted
                  ? Colors.green
                  : isExpired
                      ? Colors.red
                      : const Color(0xFF6A6A6A),
            ),
          ),
        ],
      );
    } else {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.planBooking.package?.servingCategories?.map((cat) => cat.name).where((name) => name != null).join(' / ') ?? '',
            style: appTextTheme.headlineSmall?.copyWith(
              color: const Color(0xFF6A6A6A),
            ),
          ),
          verticalSpaceRegular,
          if (isExpired || isCompleted) ...[
            Text(
              "You saved ₹xxxx with this package!",
              style: appTextTheme.bodyMedium?.copyWith(
                color: AppColors.primary,
              ),
            ),
          ],
          if (expiryDate != null) ...[
            verticalSpaceTiny,
            Text(
              isExpired
                  ? "Expired on ${AppUtils.simpleFormatDateWithYear(expiryDate)}"
                  : isCompleted
                      ? "Completed on ${AppUtils.simpleFormatDateWithYear(expiryDate)}"
                      : "Valid until ${AppUtils.simpleFormatDateWithYear(expiryDate)}",
              style: appTextTheme.headlineSmall?.copyWith(
                color: isCompleted
                    ? Colors.green
                    : isExpired
                        ? Colors.red
                        : const Color(0xFF6A6A6A),
              ),
            ),
          ],
        ],
      );
    }
  }

  Widget _buildRatingSection(double displayRating, bool isDesktop) {
    return RatingSectionWidget(
      bookingId: widget.planBooking.id ?? 0,
      displayRating: displayRating,
      ratingModel: widget.planBooking.ratings ?? RatingModel(),
      isPackage: true,
      isDeskTop: isDesktop,
    );
  }

  Widget _buildActionButtons(bool isDesktop, bool isExpired, bool isCompleted) {
    return Row(
      children: [
        OutlinedButton(
          onPressed: () {
            if (isDesktop) {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => PlanDetailsWebPage(
                            userPackage: widget.planBooking,
                          )));
            } else {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => PlanDetailsPage(
                            packageBookingId: widget.planBooking.id ?? 0,
                          )));
            }
          },
          style: ElevatedButton.styleFrom(
            side: const BorderSide(color: AppColors.primary),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            padding: EdgeInsets.symmetric(
                vertical: isDesktop ? 18 : 16.0, horizontal: 16),
          ),
          child: Text(
            'Plan details',
            style: appTextTheme.headlineSmall?.copyWith(
                fontSize: isDesktop ? 18 : 14, color: AppColors.primary),
          ),
        ),
        horizontalSpaceRegular,
        Container(
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(10),
          ),
          child: ValueListenableBuilder<bool>(
              valueListenable: _isLoadingNotifier,
              builder: (context, isLoading, _) {
                return ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: EdgeInsets.symmetric(
                        vertical: isDesktop ? 18 : 16.0, horizontal: 16),
                  ),
                  onPressed: (isLoading)
                      ? null
                      : () => _handleBookAgain(isExpired || isCompleted),
                  child: isLoading
                      ? const SizedBox(
                          height: 15,
                          width: 15,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 1,
                          ),
                        )
                      : Text(
                          (isExpired || isCompleted)
                              ? "Renew"
                              : widget.planBooking.primaryUsed == 0
                                  ? "Book now"
                                  : 'Book again',
                          style: appTextTheme.headlineSmall?.copyWith(
                            fontSize: isDesktop ? 18 : 14,
                            color: Colors.white,
                          ),
                        ),
                );
              }),
        ),
      ],
    );
  }

  Future<void> _handleBookAgain([bool isRenew = false]) async {
    _isLoadingNotifier.value = true;

    final packageType = widget.planBooking.package?.packageType;
    final optionId = widget.planBooking.selectedServiceOptionId;
    final isDesktopView = ResponsiveBreakpoints.of(context).largerThan(TABLET);

    try {
      if (packageType == 'LINKED_TO_SERVICE' || packageType == 'DIRECT') {
        // Check if package has serviceId
        final serviceId = widget.planBooking.package!.serviceId;
        
        if (serviceId != null) {
          // Package has serviceId, fetch the service
          final result = await ref
              .watch(taskRepositoryProvider)
              .fetchServiceById(serviceId);

          result.fold((error) {
            _isLoadingNotifier.value = false;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Error: ${error.message}')),
            );
          }, (service) async {
          // Check if service has addons
          final hasAddons = !(await ref
              .read(taskServiceProvider)
              .shouldSkipAddOnsStep(service));

          if (hasAddons) {
            // Show AddTaskModelSheet first
            List<AddOnModel>? addons;
            if (kIsWeb) {
              addons = await showDialog<List<AddOnModel>>(
                context: context,
                builder: (context) => CommonWebModalSheet(
                  child: IntrinsicWidth(
                    child: IntrinsicHeight(
                      child: AddonScreenModelSheet(
                        service: service,
                        isYourTaskList: false,
                        categoryId: widget.planBooking.package!.categoryIds
                                    ?.isNotEmpty ==
                                true
                            ? widget.planBooking.package!.categoryIds!.first
                            : 1,
                        packageId: widget.planBooking.package!.id,
                        packageBookingId:
                            isRenew ? null : widget.planBooking.id,
                        isPackageServiceBooking: !isRenew,
                        optionId: optionId,
                      ),
                    ),
                  ),
                ),
              );
            } else {
              addons = await showModalBottomSheet<List<AddOnModel>>(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (context) => AddonScreenModelSheet(
                  service: service,
                  isYourTaskList: false,
                  categoryId:
                      widget.planBooking.package!.categoryIds?.isNotEmpty ==
                              true
                          ? widget.planBooking.package!.categoryIds!.first
                          : 1,
                  packageId: widget.planBooking.package!.id,
                  packageBookingId: isRenew ? null : widget.planBooking.id,
                  isPackageServiceBooking: !isRenew,
                  optionId: optionId,
                ),
              );
            }

            if (addons != null) {
              // For renewal, we need to book the package directly
              if (isRenew) {
                await ref.read(taskServiceProvider).updatePriceBreakdown(
                      serviceId: service.id.toString(),
                      optionId: optionId,
                      isFromPackage: true,
                      packageId: widget.planBooking.package!.id,
                      isPackageServiceBooking: false,
                    );

                if (mounted) {
                  // Add the service to cart and navigate to cart
                  final cartItem = CartItem(
                    service: service,
                    questionOptionId: optionId,
                    addons: addons,
                    packageId: widget.planBooking.package!.id,
                    packageBookingId: null, // For renewal, no package booking ID
                    isPackageServiceBooking: false,
                    categoryId: (widget.planBooking.package!.categoryIds?.isNotEmpty ?? false)
                        ? widget.planBooking.package!.categoryIds!.first
                        : 1,
                  );
                  
                  ref.read(cartProvider.notifier).replaceCartWithItem(cartItem);
                  
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => CartScreenPage(),
                    ),
                  );
                }
              } else {
                // Regular service booking from a package
                await ref.read(taskServiceProvider).updatePriceBreakdown(
                      serviceId: service.id.toString(),
                      optionId: optionId,
                      isFromPackage: false,
                      packageId: widget.planBooking.package!.id,
                      isPackageServiceBooking: true,
                    );

                if (mounted) {
                  // For package service booking, don't add to cart count but navigate to cart
                  // The cart will handle the package service booking flow
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => CartScreenPage(),
                    ),
                  );
                }
              }
            }
          } else {
            // No addons, proceed with normal flow
            if (isRenew) {
              await ref.read(taskServiceProvider).updatePriceBreakdown(
                    serviceId: service.id.toString(),
                    optionId: optionId,
                    isFromPackage: true,
                    packageId: widget.planBooking.package!.id,
                    isPackageServiceBooking: false,
                  );

              if (mounted) {
                // Add the service to cart and navigate to cart
                final cartItem = CartItem(
                  service: service,
                  questionOptionId: optionId,
                  addons: [],
                  packageId: widget.planBooking.package!.id,
                  packageBookingId: null, // For renewal, no package booking ID
                  isPackageServiceBooking: false,
                  categoryId: widget.planBooking.package!.categoryIds?.isNotEmpty == true
                      ? widget.planBooking.package!.categoryIds!.first
                      : 1,
                );
                
                ref.read(cartProvider.notifier).replaceCartWithItem(cartItem);
                
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CartScreenPage(),
                  ),
                );
              }
            } else {
              await ref.read(taskServiceProvider).updatePriceBreakdown(
                    serviceId: service.id.toString(),
                    optionId: optionId,
                    isFromPackage: false,
                    packageId: widget.planBooking.package!.id,
                    isPackageServiceBooking: true,
                  );

              if (mounted) {
                // For package service booking, don't add to cart count but navigate to cart
                // The cart will handle the package service booking flow
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CartScreenPage(),
                  ),
                );
              }
            }
          }

          _isLoadingNotifier.value = false;
        });
        } else {
          // Package doesn't have serviceId, treat as multi-category package
          _isLoadingNotifier.value = false;
          if (isRenew) {
            // For renewal, book the package directly
            final service = ServiceModel(
              id: widget.planBooking.package!.id,
              name: widget.planBooking.package!.name,
              type: "PACKAGE",
            );

            await ref.read(taskServiceProvider).updatePriceBreakdown(
                  serviceId: service.id.toString(),
                  optionId: null,
                  isFromPackage: true,
                  packageId: widget.planBooking.package!.id,
                  isPackageServiceBooking: false,
                );

            if (mounted) {
              // Add the package to cart and navigate to cart
              final cartItem = CartItem(
                service: service,
                questionOptionId: null,
                addons: [],
                packageId: widget.planBooking.package!.id,
                packageBookingId: null, // For renewal, no package booking ID
                isPackageServiceBooking: false,
                categoryId: widget.planBooking.package!.servingCategories?.isNotEmpty == true
                    ? widget.planBooking.package!.servingCategories!.first.id!
                    : 1,
              );
              
              ref.read(cartProvider.notifier).replaceCartWithItem(cartItem);
              
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CartScreenPage(),
                ),
              );
            }
          } else {
            // Regular service selection from package
            if (isDesktopView) {
              showDialog(
                context: context,
                builder: (context) => SelectCategorySheet(
                  categoriesId: widget.planBooking.package!.servingCategories?.map((cat) => cat.id!).toList() ?? [],
                  packageBookingId: widget.planBooking.id ?? 0,
                  packageId: widget.planBooking.package?.id ?? 0,
                ),
              );
            } else {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (context) {
                  return SelectCategorySheet(
                    categoriesId: widget.planBooking.package!.servingCategories?.map((cat) => cat.id!).toList() ?? [],
                    packageBookingId: widget.planBooking.id ?? 0,
                    packageId: widget.planBooking.package?.id ?? 0,
                  );
                },
              );
            }
          }
        }
      } else {
        // For multi-category packages (MULTI_CATEGORY)
        if (isRenew) {
          // For renewal, book the package directly
          final service = ServiceModel(
            id: widget.planBooking.package!.id,
            name: widget.planBooking.package!.name,
            type: "PACKAGE",
          );

          await ref.read(taskServiceProvider).updatePriceBreakdown(
                serviceId: service.id.toString(),
                optionId: null,
                isFromPackage: true,
                packageId: widget.planBooking.package!.id,
                isPackageServiceBooking: false,
              );

          if (mounted) {
            // Add the package to cart and navigate to cart
            final cartItem = CartItem(
              service: service,
              questionOptionId: null,
              addons: [],
              packageId: widget.planBooking.package!.id,
              packageBookingId: null, // For renewal, no package booking ID
              isPackageServiceBooking: false,
              categoryId: widget.planBooking.package!.categoryIds?.isNotEmpty == true
                  ? widget.planBooking.package!.categoryIds!.first
                  : 1,
            );
            
            ref.read(cartProvider.notifier).replaceCartWithItem(cartItem);
            
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => CartScreenPage(),
              ),
            );
          }
          _isLoadingNotifier.value = false;
        } else {
          // Regular service selection from package
          if (isDesktopView) {
            showDialog(
              context: context,
              builder: (context) => SelectCategorySheet(
                categoriesId: widget.planBooking.package!.servingCategories?.map((cat) => cat.id!).toList() ?? [],
                packageBookingId: widget.planBooking.id ?? 0,
                packageId: widget.planBooking.package?.id ?? 0,
              ),
            );
          } else {
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (context) {
                return SelectCategorySheet(
                  categoriesId: widget.planBooking.package!.servingCategories?.map((cat) => cat.id!).toList() ?? [],
                  packageBookingId: widget.planBooking.id ?? 0,
                  packageId: widget.planBooking.package?.id ?? 0,
                );
              },
            );
          }
          _isLoadingNotifier.value = false;
        }
      }
    } catch (e) {
      _isLoadingNotifier.value = false;
      print('Error in _handleBookAgain: $e');
    }
  }
}
