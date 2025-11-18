import 'package:bookmytask/core/utility/app_utiles.dart';
import 'package:bookmytask/core/widgets/common_model_sheet.dart';
import 'package:bookmytask/feature/cart/widgets/task_cart_details.dart';
import 'package:bookmytask/feature/task/models/booking_data.dart';
import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:bookmytask/feature/task/providers/booking_notifier.dart';
import 'package:bookmytask/feature/cart/providers/fetch_cart_provider.dart';
import 'package:bookmytask/feature/cart/providers/cart_notifier.dart';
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
import '../../task/providers/cart_provider.dart';
import 'billing_section_web_widget.dart';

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
      required this.userData});
  final ServiceModel service;
  // final int categoryId;
  final int? optionId;
  final bool isFromPackage;
  final int? packageId;
  final bool canEditAddons;
  final int? packageBookingId;
  final bool isPackageServiceBooking;
  final UserDetailsModel userData;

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
    // final cartItems = ref.watch(cartProvider);
    final cartAsync = ref.watch(fetchCartProvider);

    // Use the same package booking detection as DetailsForBooking
    final isPackageBooking = widget.isPackageServiceBooking;

    return cartAsync.when(
      data: (cartData) {
        return Column(
          children: [
            // Show cart items if available, otherwise show single service
            if (cartData.cart != null &&
                cartData.cart!.serviceItems.isNotEmpty) ...[
              Container(
                decoration: BoxDecoration(
                  color: const Color(0XFFF2F2F2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    ...cartData.cart!.serviceItems.asMap().entries.map((entry) {
                      final index = entry.key;
                      final item = entry.value;
                      final isLast =
                          index == cartData.cart!.serviceItems.length - 1;

                      return Column(
                        children: [
                          verticalSpaceMedium,
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: TaskCartDetails(
                              serviceItems: cartData.cart?.serviceItems ?? [],
                              addonsDetails: cartData.cart?.addonsDetails,
                              packageData: cartData.cart?.packageData,
                            ),
                          ),
                          if (!isLast) ...[
                            const Divider(
                              height: 1,
                              thickness: 1,
                              color: Color(0xFFE0E0E0),
                            ),
                            verticalSpaceSmall,
                          ],
                        ],
                      );
                    }).toList(),

                    // Note about booking - only show for non-package bookings
                    if (!isPackageBooking) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          "Please note: Your booking includes 1 hour of service. If the task requires more time, our taskman will inform you in advance, and you can settle any additional charges at that point.",
                          style: appTextTheme.headlineSmall?.copyWith(
                            color: AppColors.secondary,
                          ),
                        ),
                      ),
                      verticalSpaceMedium,
                    ],
                  ],
                ),
              ),
            ] else ...[
              // Show single service when no cart items
              Container(
                decoration: BoxDecoration(
                  color: const Color(0XFFF2F2F2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: TaskCartDetails(
                    serviceItems: cartData.cart?.serviceItems ?? [],
                    addonsDetails: cartData.cart?.addonsDetails,
                    packageData: cartData.cart?.packageData,
                  ),
                ),
              ),
            ],
            // Only show ClubCardTask if user doesn't have membership
            if (widget.userData.membership == null)
              const Padding(
                padding: EdgeInsets.all(16),
                child: ClubCardTask(),
              ),
            verticalSpaceMedium,
            // Only show note widget for non-package bookings
            if (!isPackageBooking) ...[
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
                              fontSize: 18, color: AppColors.secondary),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              verticalSpaceMedium,
            ],
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0XFFF2F2F2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Tasks often booked together",
                    style: appTextTheme.bodyMedium
                        ?.copyWith(fontSize: 24, color: AppColors.primary),
                  ),
                  verticalSpaceMedium,
                  SizedBox(
                    height: 220,
                    child: ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      scrollDirection: Axis.horizontal,
                      itemCount: 10,
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: EdgeInsets.only(right: isMobile ? 16.0 : 8),
                          child: SizedBox(
                            width: 160,
                            child: TaskCard(
                              isMobile: isMobile ? true : false,
                              addIcon: true,
                              isDiscounted: false,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            verticalSpaceMedium,
            CouponWidgetWeb(),
            verticalSpaceMedium,
            (widget.isPackageServiceBooking &&
                    (bookingData.priceBreakdown?.toPay == null ||
                        (bookingData.priceBreakdown?.toPay ?? 0) <= 0))
                ? const SizedBox()
                : const BillingSectionWeb(),
          ],
        );
      },
      loading: () => CommonLoader(),
      error: (error, stack) => Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0XFFF2F2F2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'Error loading cart: $error',
              style: appTextTheme.bodySmall?.copyWith(
                color: Colors.red,
              ),
            ),
          ),
        ],
      ),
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
  const CouponWidgetWeb({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final couponsAsync = ref.watch(couponsProvider);
    final cartItems = ref.watch(cartProvider);

    // Get the applied coupon from cart items
    final appliedCoupon =
        cartItems.isNotEmpty ? cartItems.first.couponCode : null;
    final hasCoupon = appliedCoupon != null && appliedCoupon.isNotEmpty;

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
                        fontSize: 16,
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
                          ?.copyWith(fontSize: 18, color: AppColors.secondary),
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
      this.onDignityPledgeAccepted});
  final int categoryId;
  final ServiceModel? service;
  final int? optionId;
  final bool isFromPackage;
  final int? packageId;
  final int? packageBookingId;
  final bool isPackageServiceBooking;
  final bool isDignityPledgeAccepted;
  final VoidCallback? onDignityPledgeAccepted;

  @override
  ConsumerState<DetailsForBooking> createState() => _DetailsForBookingState();
}

class _DetailsForBookingState extends ConsumerState<DetailsForBooking> {
  bool _payNow = true;
  bool _useWallet = false;

  Future<void> _handleBookTask() async {
    ref.read(isLoadingBookingProvider.notifier).state = true;
    final bookingId = await ref.read(taskServiceProvider).bookTask(
          context: context,
          categoryId: widget.categoryId,
          serviceId: widget.service?.id,
          optionId: widget.optionId,
          isFromPackage: widget.isFromPackage,
          packageId: widget.packageId,
          packageBookingId: widget.packageBookingId,
          payNow: _payNow,
          useWallet: _useWallet,
        );
    ref.read(isLoadingBookingProvider.notifier).state = false;
    if (bookingId != null) {
      // Navigator.push(
      //     context,
      //     MaterialPageRoute(
      //         builder: (context) => BookingConfirmedScreen(
      //               bookingId: bookingId,
      //               isPackage: widget.isFromPackage,
      //             )));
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
              subTitle: "${bookingData.name} | +91 ${bookingData.phoneNumber}",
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
                // Use service ID directly from widget
                final serviceId = widget.service?.id;
                if (serviceId == null) {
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
                            serviceIds: [serviceId],
                          );
                        }));
              }),
        ],
        verticalSpaceRegular,
        PaymentRow(
          isLoading: isLoading,
          isFromPackage: widget.isFromPackage,
          bookingData: bookingData,
          onTap: (bookingData.taskSchedule != null || widget.isFromPackage) &&
                  widget.isDignityPledgeAccepted
              ? _handleBookTask
              : null,
          isPackageServiceBooking: widget.isPackageServiceBooking,
          payNow: _payNow,
          useWallet: _useWallet,
          isDignityPledgeAccepted: widget.isDignityPledgeAccepted,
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
      required this.onTap,
      required this.isPackageServiceBooking,
      required this.payNow,
      required this.useWallet,
      required this.isDignityPledgeAccepted,
      required this.onPaymentOptionsChanged});
  final bool isLoading;
  final bool isFromPackage;
  final BookingData bookingData;
  final Function()? onTap;
  final bool isPackageServiceBooking;
  final bool payNow;
  final bool useWallet;
  final bool isDignityPledgeAccepted;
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
    // For package bookings, always default to "Pay online"
    if (widget.isPackageServiceBooking) {
      _selectedPaymentMethod = "Pay online";
    } else {
      _selectedPaymentMethod = widget.payNow ? "Pay online" : "Pay on arrival";
    }
  }

  void _updatePaymentOptions(bool payNow, bool useWallet) {
    setState(() {
      _useWallet = useWallet;
      // For package bookings, always use "Pay online"
      if (widget.isPackageServiceBooking) {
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
    final shouldHidePaymentRow = widget.isPackageServiceBooking &&
        (widget.bookingData.priceBreakdown?.toPay == null ||
            (widget.bookingData.priceBreakdown?.toPay ?? 0) <= 0);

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
                      // Only show "Pay on arrival" for non-package bookings
                      if (!widget.isPackageServiceBooking) ...[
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
                    onPressed: widget.isLoading ? null : widget.onTap,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: widget.isDignityPledgeAccepted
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
                                    : "Pay ₹${widget.bookingData.priceBreakdown?.toPay?.toStringAsFixed(0) ?? '0'}",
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
