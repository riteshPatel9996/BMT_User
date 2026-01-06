import 'package:bookmytask/core/utility/app_utiles.dart';
import 'package:bookmytask/core/widgets/common_model_sheet.dart';
import 'package:flutter/foundation.dart';
import 'package:bookmytask/feature/cart/widgets/task_cart_details.dart';
import 'package:bookmytask/feature/task/models/booking_data.dart';
import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:bookmytask/feature/task/models/service_price_breakdown.dart';
import 'package:bookmytask/feature/task/providers/booking_notifier.dart';
import 'package:bookmytask/feature/cart/model/cart_model.dart';
import 'package:bookmytask/feature/task/providers/coupon_provider.dart';
import 'package:bookmytask/feature/task/service/task_service.dart';
import 'package:bookmytask/feature/task/widgets/add_note_modelsheet_widget.dart';
import 'package:bookmytask/feature/task/widgets/cancellation_policy_widget.dart';
import 'package:bookmytask/feature/task/widgets/club_card_task.dart';
import 'package:bookmytask/feature/task/widgets/coupon_modal_sheet_widget.dart';
import 'package:bookmytask/feature/task/widgets/cart_widget/service_agrement.dart';
import 'package:bookmytask/feature/task/widgets/sub_widget/saved_address_task_widget.dart';
import 'package:bookmytask/feature/task/widgets/sub_widget/task_schedule_widget.dart';
import 'package:bookmytask/feature/task/widgets/sub_widget/user_details_task_widget.dart';
import 'package:bookmytask/feature/user/model/address_model.dart';
import 'package:bookmytask/feature/user/model/user_model_api.dart';
import 'package:bookmytask/feature/profile/provider/fetch_wallet_balance_provider.dart';
import 'package:bookmytask/core/widgets/custom_checkbox.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../core/constants/paths.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utility/design_utility.dart';
import '../../../core/widgets/dotted_line_painter_widget.dart';
import '../../../core/widgets/loader.dart';
import '../../home/widgets/task_card.dart';
import '../../task/providers/best_selling_services_provider.dart';
import 'billing_section_web_widget.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ServiceBookingBody extends ConsumerStatefulWidget {
  const ServiceBookingBody(
      {super.key,
      required this.service,
      // required this.categoryId,
      required this.isFromPackage,
      this.optionId,
      this.packageId,
      required this.canEditAddons,
      this.packageBookingId,
      required this.isPackageServiceBooking,
      required this.userData,
      this.cart});
  final ServiceModel service;
  // final int categoryId;
  final int? optionId;
  final bool isFromPackage;
  final int? packageId;
  final bool canEditAddons;
  final int? packageBookingId;
  final bool isPackageServiceBooking;
  final UserDetailsModel userData;
  final CartResponseModel? cart;

  @override
  ConsumerState<ServiceBookingBody> createState() => _ServiceBookingBodyState();
}

class _ServiceBookingBodyState extends ConsumerState<ServiceBookingBody> {
  bool agreeToProvide = true;
  bool pledgeDignity = true;
  bool _isDignityPledgeAccepted = false; // Add dignity pledge state

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile
            ? 16
            : isTablet
                ? 32
                : 121,
      ),
      child: Column(
        children: [
          isTablet
              ? _buildMobileLayout()
              : _buildDesktopLayout(
                  isMobile,
                  widget.service,
                  // widget.categoryId,
                  2,
                  widget.optionId,
                  widget.isFromPackage,
                  widget.packageId,
                  widget.canEditAddons,
                  widget.isPackageServiceBooking),
          verticalSpaceLarge,
        ],
      ),
    );
  }

  Widget _buildMobileLayout() {
    return const Column(
      children: [],
    );
  }

  Widget _buildDesktopLayout(
      bool isMobile,
      ServiceModel service,
      int categoryId,
      int? optionId,
      bool isFromPackage,
      int? packageId,
      bool canEditAddons,
      bool isPackageServiceBooking) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isFromPackage == false) verticalStepTracker(),
        horizontalSpaceRegular,
        Expanded(
            child: DetailsForBooking(
          categoryId,
          service,
          optionId,
          cart: widget.cart,
          isFromPackage,
          packageId,
          widget.packageBookingId,
          isPackageServiceBooking,
          isDignityPledgeAccepted: _isDignityPledgeAccepted,
          onDignityPledgeAccepted: () {
            setState(() {
              _isDignityPledgeAccepted = true;
            });
          },
        )),
        horizontalSpaceMedium,
        Expanded(child: serviceBookingInfo(isMobile, service, canEditAddons)),
      ],
    );
  }

  Widget verticalStepTracker() {
    final bookingData = ref.watch(bookingProvider);

    List<bool> steps = [true, true, bookingData.taskSchedule != null, false];

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32.0),
      child: Column(
        children: List.generate(steps.length, (index) {
          bool isActive = steps[index];
          bool isLast = index == steps.length - 1;

          Color lineColor = const Color(0xff6A6A6A);
          if (!isLast) {
            lineColor =
                steps[index + 1] ? const Color(0xffFF9800) : Colors.grey;
          }

          return Column(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: isActive
                      ? const Color(0xffFF9800)
                      : const Color(0xffEBEBEB),
                  shape: BoxShape.circle,
                ),
                child: Padding(
                  padding: const EdgeInsets.only(
                      left: 7, top: 8, bottom: 8, right: 5),
                  child: SvgPicture.asset(
                    SvgPaths.whiteLogo,
                  ),
                ),
              ),
              if (!isLast)
                SizedBox(
                  height: 80,
                  child: CustomPaint(
                    painter: DottedLinePainter(color: lineColor),
                  ),
                ),
            ],
          );
        }),
      ),
    );
  }

  Widget serviceBookingInfo(
      bool isMobile, ServiceModel service, bool canEditAddons) {
    final bookingData = ref.watch(bookingProvider);
    final cartData = widget.cart;

    // Determine package types (same as mobile cart_screen.dart)
    final hasPackageData = cartData?.cart?.packageData != null;
    final hasServices = (cartData?.cart?.serviceItems.isNotEmpty) == true;
    final hasPackageBookingData = cartData?.cart?.packageBookingData != null;
    final isPurePackage = hasPackageData && !hasServices && !hasPackageBookingData;
    final isPackageServiceBooking = widget.isPackageServiceBooking;

    // If cart data is not available, show loading
    if (cartData == null) {
      return const CommonLoader();
    }

    return Column(
      children: [
            // Show cart items - TaskCartDetails handles iteration internally
            if (cartData.cart != null &&
                (cartData.cart!.serviceItems.isNotEmpty || cartData.cart!.packageData != null)) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0XFFF2F2F2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    TaskCartDetails(
                      serviceItems: isPackageServiceBooking
                          ? []
                          : (cartData.cart?.serviceItems ?? []),
                      addonsDetails: cartData.cart?.addonsDetails,
                      packageData: cartData.cart?.packageData,
                      packageBookingData: cartData.cart?.packageBookingData,
                    ),
                    // Note about booking - show different text for pure package vs package service booking (same as mobile)
                    isPurePackage
                        ? Text(
                            """Your package includes all selected services and hours. To get started, head to your Packages and schedule your first task.""",
                            style: appTextTheme.headlineSmall?.copyWith(
                              fontSize: kIsWeb ? 12 : 12.sp,
                              color: AppColors.secondary,
                            ),
                          )
                        : Text(
                            """Please note:\nYour booking includes the minimum service duration mentioned for this task. If additional time or resources are required, our Taskman will update you in advance, and extra charges will be applied only upon your approval.""",
                            style: appTextTheme.headlineSmall?.copyWith(
                              fontSize: kIsWeb ? 12 : 12.sp,
                              color: AppColors.secondary,
                            ),
                          ),
                  ],
                ),
              ),
            ],
            // Only show ClubCardTask if user doesn't have membership (same as mobile)
            if (widget.userData.membership == null ||
                widget.userData.membership?.name == "GENERAL")
              const Padding(
                padding: EdgeInsets.all(16),
                child: ClubCardTask(),
              ),
            verticalSpaceMedium,
            if (cartData.cart?.packageData == null || isPackageServiceBooking) ...[
              InkWell(
                onTap: () {
                  showDialog(
                      context: context,
                      builder: (dialogContext) =>
                          Builder(builder: (builderContext) {
                            return CommonWebModalSheet(
                                child: IntrinsicHeight(
                              child: SizedBox(
                                  width:
                                      MediaQuery.of(builderContext).size.width *
                                          0.35,
                                  child: const AddNoteModelSheet()),
                            ));
                          }));
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xffF2F2F2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 11, vertical: 11),
                          decoration: const BoxDecoration(
                            color: Color(0xffD9D9D9),
                            shape: BoxShape.circle,
                          ),
                          child: SvgPicture.asset(
                            SvgPaths.editIcon,
                            width: 18,
                            height: 18,
                            color: AppColors.secondary,
                          )),
                      horizontalSpaceSmall,
                      Expanded(
                        child: Text(
                          bookingData.notes != null &&
                                  bookingData.notes!.isNotEmpty
                              ? bookingData.notes!
                              : "Add a note for the Service Executive",
                          style: appTextTheme.titleSmall?.copyWith(
                              fontSize: kIsWeb ? 18 : 18.sp, color: AppColors.secondary),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              verticalSpaceMedium,
            ],
            // Container(
            //   padding: const EdgeInsets.all(16),
            //   decoration: BoxDecoration(
            //     color: const Color(0XFFF2F2F2),
            //     borderRadius: BorderRadius.circular(8),
            //   ),
            //   child: Column(
            //     crossAxisAlignment: CrossAxisAlignment.start,
            //     children: [
            //       Text(
            //         "Tasks often booked together",
            //         style: appTextTheme.bodyMedium
            //             ?.copyWith(fontSize: kIsWeb ? 24 : 24.sp, color: AppColors.primary),
            //       ),
            //       verticalSpaceMedium,
            //       SizedBox(
            //         height: 220,
            //         child: ListView.builder(
            //           physics: const BouncingScrollPhysics(),
            //           scrollDirection: Axis.horizontal,
            //           itemCount: 10,
            //           itemBuilder: (context, index) {
            //             return Padding(
            //               padding: EdgeInsets.only(right: isMobile ? 16.0 : 8),
            //               child: SizedBox(
            //                 width: 160,
            //                 child: TaskCard(
            //                   isMobile: isMobile ? true : false,
            //                   addIcon: true,
            //                   isDiscounted: false,
            //                 ),
            //               ),
            //             );
            //           },
            //         ),
            //       ),
            //     ],
            //   ),
            // ),
            // verticalSpaceMedium,
            // Only show coupon widget when packageData is null (same as mobile: hide for both pure packages and package service bookings)
            if (cartData.cart?.packageData == null) ...[
              CouponWidgetWeb(cart: cartData),
              verticalSpaceMedium,
            ],
            // Tasks often booked together section
            _buildBestSellingServicesCard(ref, isMobile),
            verticalSpaceMedium,
            BillingSectionWeb(
              breakDownPrice: cartData.cart?.pricingSummary ?? BreakDownPrice(),
            ),
          ],
        );
  }

  Widget _buildBestSellingServicesCard(WidgetRef ref, bool isMobile) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0XFFF2F2F2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Tasks often booked together",
            style: appTextTheme.bodyMedium?.copyWith(
              fontSize: kIsWeb ? 24 : 24.sp,
              color: AppColors.primary,
            ),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
          verticalSpaceMedium,
          SizedBox(
            height: 240,
            child: _buildBestSellingServicesList(ref, isMobile),
          ),
        ],
      ),
    );
  }

  Widget _buildBestSellingServicesList(WidgetRef ref, bool isMobile) {
    final bestSellingServicesAsync = ref.watch(bestSellingServicesProvider);
    return bestSellingServicesAsync.when(
      data: (services) {
        if (services == null || services.isEmpty) {
          return const SizedBox.shrink();
        }
        return ListView.builder(
          physics: const BouncingScrollPhysics(),
          scrollDirection: Axis.horizontal,
          itemCount: services.length > 10 ? 10 : services.length,
          itemBuilder: (context, index) {
            return Padding(
              padding: EdgeInsets.only(right: kIsWeb ? 8 : 16),
              child: SizedBox(
                width: 160,
                height: 240,
                child: ClipRect(
                  child: TaskCard(
                    isMobile: isMobile,
                    addIcon: true,
                    isDiscounted: false,
                    service: services[index],
                  ),
                ),
              ),
            );
          },
        );
      },
      loading: () => const Center(
        child: CircularProgressIndicator(
          color: AppColors.primary,
        ),
      ),
      error: (error, stack) => const SizedBox.shrink(),
    );
  }
}

class TaskInfoCard extends StatelessWidget {
  const TaskInfoCard(
      {super.key,
      this.iconPath,
      this.title,
      this.subTitle,
      this.description,
      required this.onTap,
      this.widget,
      this.isPay = false,
      this.iconWidget = false});
  final bool iconWidget;
  final String? iconPath;
  final String? title;
  final String? subTitle;
  final String? description;
  final void Function()? onTap;
  final Widget? widget;
  final bool isPay;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0XFFF2F2F2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          iconWidget
              ? const SizedBox.shrink()
              : Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: Color(0xffE5E5E5),
                    shape: BoxShape.circle,
                  ),
                  child: SvgPicture.asset(
                    iconPath!,
                    height: 32,
                    width: 32,
                    color: AppColors.secondary,
                  ),
                ),
          horizontalSpaceSmall,
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                isPay
                    ? Flexible(child: (widget ?? const SizedBox()))
                    : Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (title != null)
                              Text(
                                title ?? '',
                                style: appTextTheme.titleSmall,
                                overflow: TextOverflow.ellipsis,
                              ),
                            if (subTitle != null) ...[
                              verticalSpaceSmall,
                              Text(
                                subTitle ?? '',
                                style: appTextTheme.bodyMedium
                                    ?.copyWith(color: Colors.black),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 2,
                              ),
                            ],
                            if (description != null)
                              Text(
                                description ?? '',
                                style: appTextTheme.headlineSmall
                                    ?.copyWith(color: AppColors.secondary),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 3,
                              ),
                          ],
                        ),
                      ),
                isPay
                    ? const SizedBox.shrink()
                    : InkWell(
                        onTap: onTap,
                        child: SvgPicture.asset(
                          SvgPaths.editIcon,
                          height: 18,
                          width: 18,
                        ))
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class CouponWidgetWeb extends ConsumerWidget {
  const CouponWidgetWeb({required this.cart, super.key});
  final CartResponseModel? cart;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final couponsAsync = ref.watch(couponsProvider);

    // Get the applied coupon from the new cart system (same as mobile)
    final appliedCoupon = cart?.cart?.couponCode?.trim();
    final couponDiscount = cart?.cart?.pricingSummary?.totalCouponDiscountAvailed ?? 0.0;
    final hasCoupon = (appliedCoupon != null && 
                       appliedCoupon.isNotEmpty && 
                       couponDiscount > 0);

    return InkWell(
      onTap: () async {
        await showDialog(
          context: context,
          builder: (context) => CommonWebModalSheet(
            paddding: 0,
            child: SizedBox(
                height: MediaQuery.of(context).size.height * 0.60,
                width: MediaQuery.of(context).size.width * 0.40,
                child: const CouponModalSheet()),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xffF2F2F2),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: const BoxDecoration(
                color: Color(0xffE5E5E5),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.percent,
                size: 21,
                color: AppColors.secondary,
              ),
            ),
            horizontalSpaceSmall,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (hasCoupon) ...[
                    Text(
                      "Applied: $appliedCoupon",
                      style: appTextTheme.titleSmall?.copyWith(
                        fontSize: kIsWeb ? 16 : 16.sp,
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      "Tap to change coupon",
                      style: appTextTheme.bodySmall?.copyWith(
                        color: AppColors.secondary,
                      ),
                    ),
                  ] else ...[
                    Text(
                      "Apply coupons & offers",
                      style: appTextTheme.titleSmall
                          ?.copyWith(fontSize: kIsWeb ? 18 : 18.sp, color: AppColors.secondary),
                    ),
                  ],
                ],
              ),
            ),
            if (!hasCoupon) // Only show offer count when no coupon is applied
              couponsAsync.when(
                data: (couponResponse) {
                  final count = couponResponse.count;
                  if (count > 0) {
                    return Text(
                      count == 1 ? "1 offer" : "$count offers",
                      style: appTextTheme.titleSmall,
                    );
                  }
                  return const SizedBox.shrink(); // Hide when count is 0
                },
                loading: () => const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor:
                        AlwaysStoppedAnimation<Color>(AppColors.primary),
                  ),
                ),
                error: (_, __) => const SizedBox.shrink(), // Hide on error
              )
            else
              const SizedBox.shrink(), // Placeholder when coupon is applied
            const Icon(
              Icons.keyboard_arrow_right,
              color: AppColors.primary,
            ),
          ],
        ),
      ),
    );
  }
}

class DetailsForBooking extends ConsumerStatefulWidget {
  const DetailsForBooking(
      this.categoryId,
      this.service,
      this.optionId,
      this.isFromPackage,
      this.packageId,
      this.packageBookingId,
      this.isPackageServiceBooking,
      {super.key,
      this.isDignityPledgeAccepted = false,
      this.onDignityPledgeAccepted,
      this.cart});
  final int categoryId;
  final ServiceModel? service;
  final int? optionId;
  final bool isFromPackage;
  final int? packageId;
  final int? packageBookingId;
  final bool isPackageServiceBooking;
  final bool isDignityPledgeAccepted;
  final VoidCallback? onDignityPledgeAccepted;
  final CartResponseModel? cart;

  @override
  ConsumerState<DetailsForBooking> createState() => _DetailsForBookingState();
}

class _DetailsForBookingState extends ConsumerState<DetailsForBooking> {
  bool _payNow = true;
  bool _useWallet = false;

  Future<void> _handleBookTask() async {
    ref.read(isLoadingBookingProvider.notifier).state = true;
    try {
      // Use bookTaskFromCart (same as mobile) - doesn't require fetchCurrentUserProvider
      await ref.read(taskServiceProvider).bookTaskFromCart(
            context: context,
            payNow: _payNow,
            useWallet: _useWallet,
          );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        ref.read(isLoadingBookingProvider.notifier).state = false;
      }
    }
  }

  void _onPaymentOptionsChanged(bool payNow, bool useWallet) {
    setState(() {
      _payNow = payNow;
      _useWallet = useWallet;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bookingData = ref.watch(bookingProvider);
    final isLoading = ref.watch(isLoadingBookingProvider);
    return Column(
      children: [
        // Only show booking details for non-package bookings
        if (widget.isFromPackage == false &&
            !widget.isPackageServiceBooking) ...[
          TaskInfoCard(
              iconPath: SvgPaths.person,
              title: "Booking for",
              subTitle: "${bookingData.name} | ${AppUtils.formatPhoneNumber(bookingData.phoneNumber)}",
              onTap: () {
                showDialog(
                    context: context,
                    builder: (dialogContext) =>
                        Builder(builder: (builderContext) {
                          return CommonWebModalSheet(
                              child: SizedBox(
                                  width:
                                      MediaQuery.of(builderContext).size.width *
                                          0.35,
                                  child: const UserDetailsModelSheet()));
                        }));
              }),
          verticalSpaceRegular,
          TaskInfoCard(
              iconPath: SvgPaths.locationOn,
              title: "Address",
              subTitle: bookingData.address?.addressName ?? '',
              description:
                  AppUtils.formatAddress(bookingData.address ?? AddressModel()),
              onTap: () {
                showDialog(
                    context: context,
                    builder: (dialogContext) =>
                        Builder(builder: (builderContext) {
                          return CommonWebModalSheet(
                              child: SizedBox(
                                  width:
                                      MediaQuery.of(builderContext).size.width *
                                          0.35,
                                  height: MediaQuery.of(builderContext)
                                          .size
                                          .height *
                                      0.5,
                                  child: const SavedAddressModelSheet()));
                        }));
              }),
          verticalSpaceRegular,
          TaskInfoCard(
              iconPath: SvgPaths.calenderClock,
              title: "Task scheduled for",
              subTitle: bookingData.taskSchedule != null
                  ? AppUtils.formatScheduleDateTime(bookingData.taskSchedule!)
                  : 'Choose a date to schedule',
              onTap: () {
                // Get service IDs from cart data passed from WebCartPage, same as mobile
                final cartData = widget.cart;
                final isPackageServiceBooking = widget.isPackageServiceBooking;
                
                List<int> serviceIds;
                
                if (isPackageServiceBooking &&
                    cartData?.cart?.packageBookingData != null &&
                    cartData!.cart!.packageBookingData!.packageServiceId != null) {
                  // For package service bookings, use packageServiceId
                  serviceIds = [cartData.cart!.packageBookingData!.packageServiceId!];
                } else if (cartData?.cart?.serviceItems.isNotEmpty == true) {
                  // For regular services, get all service IDs from cart
                  serviceIds = cartData!.cart!.serviceItems
                      .map((item) => item.serviceId)
                      .toList();
                } else if (widget.service?.id != null) {
                  // Fallback to widget service ID if cart is empty
                  serviceIds = [widget.service!.id!];
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Service ID not available'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }

                showDialog(
                    context: context,
                    builder: (dialogContext) =>
                        Builder(builder: (builderContext) {
                          return TaskScheduleModelSheet(
                            serviceIds: serviceIds,
                          );
                        }));
              }),
        ],
       if(widget.cart?.cart?.packageData == null) verticalSpaceRegular,
        PaymentRow(
          isLoading: isLoading,
          isFromPackage: widget.isFromPackage,
          bookingData: bookingData,
          cart: widget.cart,
          onTap: _handleBookTask,
          isPackageServiceBooking: widget.isPackageServiceBooking,
          payNow: _payNow,
          useWallet: _useWallet,
          onPaymentOptionsChanged: _onPaymentOptionsChanged,
        ),
        verticalSpaceMediumLarge,
        const ServiceAgreementList(),
        verticalSpaceMedium,
        const CancellationPolicyWidget(),
      ],
    );
  }
}

class PaymentRow extends StatefulWidget {
  const PaymentRow(
      {super.key,
      required this.isLoading,
      required this.isFromPackage,
      required this.bookingData,
      required this.cart,
      required this.onTap,
      required this.isPackageServiceBooking,
      required this.payNow,
      required this.useWallet,
      required this.onPaymentOptionsChanged});
  final bool isLoading;
  final bool isFromPackage;
  final BookingData bookingData;
  final CartResponseModel? cart;
  final Function()? onTap;
  final bool isPackageServiceBooking;
  final bool payNow;
  final bool useWallet;
  final void Function(bool, bool)? onPaymentOptionsChanged;

  @override
  State<PaymentRow> createState() => _PaymentRowState();
}

class _PaymentRowState extends State<PaymentRow> {
  late bool _useWallet;
  bool _isPaymentOptionsExpanded = false;
  String? _selectedPaymentMethod = "Pay online";

  @override
  void initState() {
    super.initState();
    // Initialize with passed values
    _useWallet = widget.useWallet;
    // For package bookings (both pure packages and package service bookings), always default to "Pay online"
    final hasPackageData = widget.cart?.cart?.packageData != null;
    final hasServices = (widget.cart?.cart?.serviceItems.isNotEmpty) == true;
    final hasPackageBookingData = widget.cart?.cart?.packageBookingData != null;
    final isPurePackage = hasPackageData && !hasServices && !hasPackageBookingData;
    final isAnyPackage = isPurePackage || widget.isPackageServiceBooking;
    
    if (isAnyPackage) {
      _selectedPaymentMethod = "Pay online";
    } else {
      _selectedPaymentMethod = widget.payNow ? "Pay online" : "Pay on arrival";
    }
  }

  void _updatePaymentOptions(bool payNow, bool useWallet) {
    setState(() {
      _useWallet = useWallet;
      // For package bookings (both pure packages and package service bookings), always use "Pay online"
      final hasPackageData = widget.cart?.cart?.packageData != null;
      final hasServices = (widget.cart?.cart?.serviceItems.isNotEmpty) == true;
      final hasPackageBookingData = widget.cart?.cart?.packageBookingData != null;
      final isPurePackage = hasPackageData && !hasServices && !hasPackageBookingData;
      final isAnyPackage = isPurePackage || widget.isPackageServiceBooking;
      
      if (isAnyPackage) {
        _selectedPaymentMethod = "Pay online";
      } else {
        _selectedPaymentMethod = payNow ? "Pay online" : "Pay on arrival";
      }
    });
    // Call the callback to update parent
    widget.onPaymentOptionsChanged?.call(payNow, useWallet);
  }

  @override
  Widget build(BuildContext context) {
    // Use cart pricingSummary (same as mobile) instead of bookingData.priceBreakdown
    final cartToPay = widget.cart?.cart?.pricingSummary?.toPay ?? 0.0;
    final shouldHidePaymentRow = widget.isPackageServiceBooking &&
        cartToPay <= 0;

    // Determine package types (same as mobile)
    final hasPackageData = widget.cart?.cart?.packageData != null;
    final hasServices = (widget.cart?.cart?.serviceItems.isNotEmpty) == true;
    final hasPackageBookingData = widget.cart?.cart?.packageBookingData != null;
    final isPurePackage = hasPackageData && !hasServices && !hasPackageBookingData;
    final isAnyPackage = isPurePackage || widget.isPackageServiceBooking;

    // Check required fields same as mobile (cart_screen.dart lines 824-855)
    final hasScheduleSlot = widget.cart?.cart?.scheduleSlot != null;
    final hasName = widget.bookingData.name != null && 
                    widget.bookingData.name!.isNotEmpty;
    final hasPhone = widget.bookingData.phoneNumber != null && 
                     widget.bookingData.phoneNumber!.isNotEmpty;
    final hasAddress = widget.bookingData.address != null;
    
    // Determine if button should be enabled based on booking type (same as mobile)
    bool hasRequiredFields = false;
    
    if (isPurePackage) {
      // Pure Package: No requirements - always enable if not loading
      hasRequiredFields = true;
    } else if (widget.isPackageServiceBooking) {
      // Package Service Booking: Require name, phone, address, scheduleSlot
      hasRequiredFields = hasName && hasPhone && hasAddress && hasScheduleSlot;
    } else {
      // Pure Service Booking: Require name, phone, address, scheduleSlot
      hasRequiredFields = hasName && hasPhone && hasAddress && hasScheduleSlot;
    }

    final isButtonEnabled = !widget.isLoading && hasRequiredFields;

    return Column(
      children: [
        TaskInfoCard(
          iconWidget: true,
          iconPath: null,
          isPay: true,
          widget: Column(
            children: [
              if (_isPaymentOptionsExpanded) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    children: [
                      verticalSpaceMedium,
                      _buildPaymentOption(
                        path: SvgPaths.creditCard,
                        title: "Pay online",
                        isSelected: _selectedPaymentMethod == "Pay online",
                      ),
                      // Only show "Pay on arrival" for non-package bookings (hide for both pure packages and package service bookings)
                      if (!isAnyPackage) ...[
                        verticalSpaceRegular,
                        _buildPaymentOption(
                          path: SvgPaths.payments,
                          title: "Pay on arrival",
                          isSelected:
                              _selectedPaymentMethod == "Pay on arrival",
                        ),
                      ],
                      verticalSpaceRegular,
                      Consumer(
                        builder: (context, ref, child) {
                          final walletBalanceAsync =
                              ref.watch(walletBalanceProvider);
                          return walletBalanceAsync.when(
                            data: (wallet) {
                              final walletBalance = wallet.balance ?? 0.0;
                              if (walletBalance <= 0) {
                                return const SizedBox.shrink();
                              }
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                    vertical: 16, horizontal: 8),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xffFFBB00),
                                      Color(0xffFF9800)
                                    ],
                                    begin: Alignment.centerLeft,
                                    end: Alignment.centerRight,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    CustomCheckbox(
                                      size: 24,
                                      activeBorderColor: Colors.white,
                                      inactiveBorderColor: Colors.white,
                                      activeColor: Colors.transparent,
                                      inactiveColor: Colors.transparent,
                                      value: _useWallet,
                                      onChanged: (value) {
                                        setState(() {
                                          _useWallet = value ?? false;
                                        });
                                        _updatePaymentOptions(
                                            _selectedPaymentMethod ==
                                                "Pay online",
                                            _useWallet);
                                      },
                                    ),
                                    horizontalSpaceSmall,
                                    Text(
                                      "Use your wallet balance of ₹${walletBalance.toStringAsFixed(0)}",
                                      style: appTextTheme.labelMedium
                                          ?.copyWith(color: Colors.white),
                                    )
                                  ],
                                ),
                              );
                            },
                            loading: () => const SizedBox.shrink(),
                            error: (error, stack) => const SizedBox.shrink(),
                          );
                        },
                      )
                    ],
                  ),
                ),
                verticalSpaceMedium,
                const Divider(
                  height: 1,
                  color: Color(0xffCACACA),
                ),
                verticalSpaceMedium
              ],
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          _isPaymentOptionsExpanded =
                              !_isPaymentOptionsExpanded;
                        });
                      },
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: const BoxDecoration(
                              color: Color(0xffE5E5E5),
                              shape: BoxShape.circle,
                            ),
                            child: SvgPicture.asset(
                              _selectedPaymentMethod == "Pay online"
                                  ? SvgPaths.creditCard
                                  : SvgPaths.payments,
                              height: 32,
                              width: 32,
                              color: AppColors.secondary,
                            ),
                          ),
                          horizontalSpaceSmall,
                          Text(
                            _selectedPaymentMethod ?? "Pay online",
                            style: appTextTheme.bodyMedium
                                ?.copyWith(color: Colors.black),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 2,
                          ),
                          horizontalSpaceTiny,
                          Icon(
                            _isPaymentOptionsExpanded
                                ? Icons.keyboard_arrow_up
                                : Icons.keyboard_arrow_down,
                            color: Colors.black,
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Pay button
                  ElevatedButton(
                    onPressed: isButtonEnabled ? widget.onTap : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isButtonEnabled
                          ? AppColors.primary
                          : Colors.grey,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 40, vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      elevation: 0,
                    ),
                    child: widget.isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: Center(
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2.0,
                              ),
                            ),
                          )
                        : Text(
                            shouldHidePaymentRow
                                ? "Book Now"
                                : _selectedPaymentMethod == "Pay on arrival"
                                    ? "Book task"
                                    : "Pay ₹${cartToPay.toStringAsFixed(0)}",
                            style: appTextTheme.labelMedium?.copyWith(
                              color: Colors.white,
                            ),
                          ),
                  ),
                ],
              )
            ],
          ),
          onTap: () {},
        ),
      ],
    );
  }

  Widget _buildPaymentOption({
    required String title,
    required String path,
    bool isSelected = false,
  }) {
    return InkWell(
      onTap: () {
        setState(() {
          _selectedPaymentMethod = title;
          _isPaymentOptionsExpanded = false;
          _updatePaymentOptions(title == "Pay online", _useWallet);
        });
      },
      child: Row(
        children: [
          SvgPicture.asset(
            path,
            height: 32,
            width: 32,
          ),
          horizontalSpaceSmall,
          Expanded(
            child: Text(
              title,
              style: appTextTheme.labelMedium?.copyWith(
                color: AppColors.secondary,
              ),
            ),
          ),
          const Icon(
            Icons.arrow_forward_ios_rounded,
            color: Color(0xffD9D9D9),
            size: 20,
          ),
        ],
      ),
    );
  }
}
