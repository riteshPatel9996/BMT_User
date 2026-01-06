import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/app_utiles.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/symmetric_padding.dart';
import 'package:bookmytask/feature/profile/widgets/contact_details_widget.dart';
import 'package:bookmytask/feature/service/web_widgets/billing_section_web_widget.dart';
import 'package:bookmytask/feature/service/web_widgets/bmt_assurance.dart';
import 'package:bookmytask/feature/task/models/user_package.dart';
import 'package:bookmytask/feature/task/models/service_price_breakdown.dart';
import 'package:bookmytask/feature/task/widgets/cancellation_policy_widget.dart';
import 'package:bookmytask/feature/user/model/address_model.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:bookmytask/feature/profile/provider/get_user_service_bookings_provider.dart';
import 'package:bookmytask/feature/profile/provider/get_user_package_bookings_provider.dart';
import 'package:bookmytask/feature/profile/model/booking_detail_model.dart';

import '../../../core/widgets/loader.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class BookingConfirmedScreen extends ConsumerStatefulWidget {
  const BookingConfirmedScreen(
      {this.bookingId, this.isPackage = false, super.key});
  final int? bookingId;
  final bool isPackage;

  @override
  ConsumerState<BookingConfirmedScreen> createState() =>
      _BookingConfirmedScreenState();
}

class _BookingConfirmedScreenState
    extends ConsumerState<BookingConfirmedScreen> {
  @override
  Widget build(BuildContext context) {
    return BookingConfirmationContent(
      bookingId: widget.bookingId,
      isPackage: widget.isPackage,
    );
  }
}

class BookingConfirmationContent extends ConsumerStatefulWidget {
  const BookingConfirmationContent(
      {super.key, required this.bookingId, required this.isPackage});
  final int? bookingId;
  final bool isPackage;

  @override
  ConsumerState<BookingConfirmationContent> createState() =>
      _BookingConfirmationContentState();
}

class _BookingConfirmationContentState
    extends ConsumerState<BookingConfirmationContent> {
  bool _isExpanded = false;

  void _navigateToHome(BuildContext context) {
    Future.microtask(() {
      if (!mounted) return;
      final root = context.router.root;
      root.popUntilRoot();
      root.push(BottomNavBarRoute(currentIndex: 0));
    });
  }

  void _navigateToProfile(BuildContext context) {
    Future.microtask(() {
      if (!mounted) return;
      final root = context.router.root;
      root.popUntilRoot();
      root.push(BottomNavBarRoute(currentIndex: 2));
    });
  }

  @override
  Widget build(BuildContext context) {
    final bookingConfirmDetails =
        ref.watch(getServiceBookingDetailsProvider(widget.bookingId ?? 0));
    final packageBookingConfirmDetails =
        ref.watch(getPackageBookingDetailsProvider(widget.bookingId ?? 0));
    return WillPopScope(
      onWillPop: () async {
        _navigateToHome(context);
        return false;
      },
      child: Scaffold(
        body: SafeArea(
        child: SingleChildScrollView(
            child: widget.isPackage
                ? packageBookingConfirmDetails.when(
                    data: (packageDetails) {
                      if (packageDetails.packageBooking == null) {
                        return const Center(
                          child: Text('No package booking details found.'),
                        );
                      }

                      final userPackage = UserPackage(
                        id: packageDetails.packageBooking?.id,
                        createdAt: packageDetails.packageBooking?.createdAt,
                        updatedAt: packageDetails.packageBooking?.updatedAt,
                        userId: packageDetails.packageBooking?.userId,
                        packageId: packageDetails.packageBooking?.packageId,
                        primaryTotal:
                            packageDetails.packageBooking?.primaryTotal,
                        primaryUsed:
                            packageDetails.packageBooking?.primaryUsed,
                        primaryUnit:
                            packageDetails.packageBooking?.primaryUnit,
                        secondaryTotal:
                            packageDetails.packageBooking?.secondaryTotal,
                        secondaryUsed:
                            packageDetails.packageBooking?.secondaryUsed,
                        secondaryUnit:
                            packageDetails.packageBooking?.secondaryUnit,
                        isActive: packageDetails.packageBooking?.isActive,
                        selectedServiceOptionId: packageDetails
                            .packageBooking?.selectedServiceOptionId,
                        razorpayOrderId:
                            packageDetails.packageBooking?.razorpayOrderId,
                        razorpayPaymentId:
                            packageDetails.packageBooking?.razorpayPaymentId,
                        status: packageDetails.packageBooking?.status,
                        intendedWalletDeduction: packageDetails
                            .packageBooking?.intendedWalletDeduction,
                        categoryId: packageDetails.packageBooking?.categoryId,
                        planId: packageDetails.packageBooking?.planId,
                        expiryAt: packageDetails.expiryOn,
                        pricingBreakdown: packageDetails.pricingBreakdown,
                        package: packageDetails.package != null
                            ? Package(
                                id: packageDetails.package?.id,
                                name: packageDetails.package?.name,
                                description:
                                    packageDetails.package?.description,
                                packageType:
                                    packageDetails.package?.packageType,
                                servingCategories:
                                    packageDetails.package?.servingCategories
                                        ?.map((cat) => ServingCategory(
                                              id: cat.id,
                                              name: cat.name,
                                              description: cat.description,
                                            ))
                                        .toList(),
                              )
                            : null,
                      );

                      return bookingBody(
                          context: context,
                          isPackage: true,
                          packageDetails: userPackage);
                    },
                    error: (er, st) => Text(er.toString()),
                    loading: () =>
                        SizedBox(
                          height: MediaQuery.of(context).size.height * 1,
                          child: const Center(
                            child: CommonScreenNavLoader(),
                          ),
                        ),)
                : bookingConfirmDetails.when(
                    data: (details) {
                      return bookingBody(
                          context: context,
                          isPackage: false,
                          bookingDetails: details);
                    },
                    error: (er, st) => Text(er.toString()),
                    loading: () =>

                        SizedBox(
                          height: MediaQuery.of(context).size.height * 1,
                          child: const Center(
                            child: CommonScreenNavLoader(),
                          ),
                        ),)
        ),
      ),
    ),
    );
  }

  Widget bookingBody({
    required BuildContext context,
    required bool isPackage,
    BookingDetailsModel? bookingDetails,
    UserPackage? packageDetails,
  }) {
    final isMembershipDiscountService = bookingDetails?.pricingBreakdown?.items
            ?.any((item) => item.isMembershipDiscount == true) ??
        false;
    final isMembershipDiscountPackage = packageDetails?.pricingBreakdown?.items
            ?.any((item) => item.isMembershipDiscount == true) ??
        false;
    return SymmetricPadding(
      vertical: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            InkWell(
                onTap: () {
                  _navigateToHome(context);
                },
                child: const Icon(Icons.keyboard_arrow_left)),
            Text(
              isPackage ? "Package Booking Confirmed!" : "Booking Confirmed!",
              style: appTextTheme.titleSmall,
            ),
            const Spacer(),
            InkWell(
              onTap: () {
                _navigateToProfile(context);
              },
              child: const Icon(
                Icons.person_outline_outlined,
                color: AppColors.secondary,
              ),
            )
          ]),
          verticalSpaceMedium,
          Container(
            width: double.infinity,
            height: MediaQuery.of(context).size.height * .2,
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                image: const DecorationImage(
                    image: AssetImage(AppPaths.appRunningPic),
                    fit: BoxFit.cover)),
          ),
          verticalSpaceMedium,
          Row(
            children: [
              SvgPicture.asset(
                SvgPaths.logo,
                color: const Color(0xffFF9800),
                height: kIsWeb ? 56 : 45,
                width: kIsWeb ? 56 : 45,
              ),
              horizontalSpaceSmall,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Woohoo!",
                    style: appTextTheme.titleLarge,
                  ),
                  Text(
                    "Your space just got a happiness upgrade!",
                    style: appTextTheme.headlineSmall
                        ?.copyWith(color: AppColors.secondary),
                  ),
                ],
              )
            ],
          ),
          verticalSpaceMedium,
          const Divider(
            color: AppColors.secondary,
          ),
          verticalSpaceMedium,
          Text(
            "What's next?",
            style: appTextTheme.titleMedium,
          ),
          verticalSpaceMedium,
          const ServiceTimelineCard(),
          verticalSpaceMedium,
          TaskDetailsCard(
            isPackage: widget.isPackage,
            packageDetails: packageDetails,
            bookingDetails: bookingDetails,
          ),
          verticalSpaceMedium,
          const ClubCard(),
          verticalSpaceMedium,
          widget.isPackage
              ? const SizedBox.shrink()
              : Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0XFFF2F2F2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      bookingInfoCard(
                          context,
                          const Icon(
                            Icons.person_outline_outlined,
                            color: Color(0xffCACACA),
                          ),
                          "Contact details",
                          "${bookingDetails?.name} | ${AppUtils.formatPhoneNumber(bookingDetails?.phone)}"),
                      verticalSpaceSmall,
                      const Divider(),
                      verticalSpaceSmall,
                      bookingInfoCard(
                          context,
                          const Icon(
                            Icons.location_on_outlined,
                            color: Color(0xffCACACA),
                          ),
                          "Address",
                          "${bookingDetails?.address?.name} \n${AppUtils.formatAddress(AddressModel(
                            area: bookingDetails?.address?.area,
                            addressName: bookingDetails?.address?.name,
                            pincode: bookingDetails?.address?.pincode,
                            buildingName: bookingDetails?.address?.buildingName,
                            houseFlatFloorNo:
                                bookingDetails?.address?.houseFlatFloor,
                          ))}"),
                      verticalSpaceSmall,
                      const Divider(),
                      verticalSpaceSmall,
                      bookingInfoCard(
                          context,
                          SvgPicture.asset(SvgPaths.calenderClock,
                              width: 20,
                              height: 20,
                              color: const Color(0xffCACACA)),
                          "Task scheduled for",
                          AppUtils.formatScheduleDateTime(bookingDetails
                                      ?.scheduleSlot !=
                                  null
                              ? DateTime.parse(bookingDetails?.scheduleSlot ?? '')
                                  .toLocal()
                              : DateTime.now())),
                      verticalSpaceSmall,
                      const Divider(),
                      verticalSpaceSmall,
                      bookingInfoCard(
                              context,
                              SvgPicture.asset(
                                SvgPaths.editIcon,
                                width: 20,
                                height: 20,
                                colorFilter: const ColorFilter.mode(AppColors.secondary, BlendMode.srcIn),
                                // color: const Color(0xffCACACA),
                              ),
                              "Note for the task man",
                              bookingDetails?.note ?? 'No note provided',
                            )
                    ],
                  ),
                ),
          verticalSpaceMedium,
          const BmTaskAssuranceCard(),
          verticalSpaceMedium,
          BillingDetails(
            priceBreakdown: isPackage
                ? (packageDetails?.pricingBreakdown ?? BreakDownPrice())
                : (bookingDetails?.pricingBreakdown ?? BreakDownPrice()),
            title: "Payment details",
          ),
          // Container(
          //   width: double.infinity,
          //   padding: const EdgeInsets.all(16),
          //   decoration: BoxDecoration(
          //     color: const Color(0XFFF2F2F2),
          //     borderRadius: BorderRadius.circular(12),
          //   ),
          //   child: Column(
          //     crossAxisAlignment: CrossAxisAlignment.start,
          //     children: [
          //       // Text(
          //       //   "Payment details",
          //       //   style: appTextTheme.bodyMedium
          //       //       ?.copyWith(color: AppColors.primary),
          //       // ),
          //       // verticalSpaceRegular,
          //       // (isPackage
          //       //         ? (packageDetails?.pricingBreakdown?.discountTotal !=
          //       //                 null &&
          //       //             (packageDetails?.pricingBreakdown?.discountTotal ?? 0) >
          //       //                 0)
          //       //         : (bookingDetails?.pricingBreakdown?.discountTotal !=
          //       //                 null &&
          //       //             (bookingDetails?.pricingBreakdown?.discountTotal ?? 0) >
          //       //                 0))
          //       //     ? Container(
          //       //         padding: const EdgeInsets.symmetric(
          //       //             horizontal: 12, vertical: 6),
          //       //         decoration: BoxDecoration(
          //       //           gradient: isMembershipDiscountPackage ||
          //       //                   isMembershipDiscountService
          //       //               ? const LinearGradient(
          //       //                   begin: Alignment.topCenter,
          //       //                   end: Alignment.bottomCenter,
          //       //                   colors: [
          //       //                       Color(0xff61007D),
          //       //                       Color(0xffB000E3),
          //       //                     ])
          //       //               : null,
          //       //           color: isMembershipDiscountPackage ||
          //       //                   isMembershipDiscountService
          //       //               ? null
          //       //               : Colors.grey[300],
          //       //           borderRadius: BorderRadius.circular(5),
          //       //         ),
          //       //         child: Text(
          //       //           isPackage
          //       //               ? isMembershipDiscountPackage
          //       //                   ? "You saved ₹${packageDetails?.pricingBreakdown?.discountTotal?.toStringAsFixed(0)} with BMT club! "
          //       //                   : "You saved ₹${packageDetails?.pricingBreakdown?.discountTotal}! "
          //       //               : isMembershipDiscountService
          //       //                   ? "You saved ₹${bookingDetails?.pricingBreakdown?.discountTotal?.toStringAsFixed(0)} with BMT club! "
          //       //                   : "You saved ₹${bookingDetails?.pricingBreakdown?.discountTotal}! ",
          //       //           style: appTextTheme.titleSmall?.copyWith(
          //       //               fontSize: 15.sp,
          //       //               decorationColor: const Color(0xFFF8AF3C),
          //       //               color: isMembershipDiscountPackage ||
          //       //                       isMembershipDiscountService
          //       //                   ? null
          //       //                   : Colors.black87,
          //       //               foreground: isMembershipDiscountPackage ||
          //       //                       isMembershipDiscountService
          //       //                   ? (Paint()
          //       //                     ..shader = const LinearGradient(
          //       //                       colors: [
          //       //                         Color(0xFFFFEA75),
          //       //                         Color(0xFFFEE66C),
          //       //                         Color(0xFFFDD84E),
          //       //                         Color(0xFFF8AF3C),
          //       //                         Color(0xFFBD7611),
          //       //                       ],
          //       //                       stops: [0.0, 0.25, 0.5, 0.75, 1.0],
          //       //                     ).createShader(
          //       //                       const Rect.fromLTWH(
          //       //                           0.0, 0.0, 230.0, 50.0),
          //       //                     ))
          //       //                   : null),
          //       //         ))
          //       //     : const SizedBox.shrink(),
          //       // verticalSpaceSmall,
          //       // Row(
          //       //   children: [
          //       //     SvgPicture.asset(SvgPaths.pay),
          //       //     horizontalSpaceSmall,
          //       //     Column(
          //       //       crossAxisAlignment: CrossAxisAlignment.start,
          //       //       children: [
          //       //         Text(
          //       //           "Payment mode",
          //       //           style: appTextTheme.titleSmall
          //       //               ?.copyWith(color: Colors.black, fontSize: 14.sp),
          //       //         ),
          //       //         verticalSpaceSmall,
          //       //         Text(
          //       //           isPackage
          //       //               ? "Amazon pay wallet | ₹${packageDetails?.pricingBreakdown?.toPay}"
          //       //               : "Amazon pay wallet | ₹${bookingDetails?.pricingBreakdown?.toPay}",
          //       //           style: appTextTheme.headlineSmall?.copyWith(
          //       //             color: const Color(0xff6A6A6A),
          //       //           ),
          //       //         ),
          //       //       ],
          //       //     )
          //       //   ],
          //       // ),
          //       // const Divider(),
          //       if (_isExpanded)
          //         Column(
          //           children: [
          //             BillingDetails(
          //                 priceBreakdown: isPackage
          //                     ? (packageDetails?.pricingBreakdown ?? BreakDownPrice())
          //                     : (bookingDetails?.pricingBreakdown ?? BreakDownPrice()),
          //               title: "Payment details",
          //             ),
          //             verticalSpaceSmall,
          //             const Divider(
          //               color: AppColors.secondary,
          //             ),
          //           ],
          //         ),
          //       InkWell(
          //         onTap: () {
          //           setState(() {
          //             _isExpanded = !_isExpanded;
          //           });
          //         },
          //         child: Row(
          //           mainAxisAlignment: MainAxisAlignment.start,
          //           children: [
          //             Text(
          //               "To pay",
          //               style: appTextTheme.titleSmall
          //                   ?.copyWith(color: Colors.black),
          //             ),
          //             const Spacer(),
          //             Text(
          //               isPackage
          //                   ? "₹ ${packageDetails?.pricingBreakdown?.toPay}"
          //                   : "₹ ${bookingDetails?.pricingBreakdown?.toPay}",
          //               style: appTextTheme.titleSmall
          //                   ?.copyWith(color: Colors.black),
          //             ),
          //             horizontalSpaceTiny,
          //             Icon(
          //               _isExpanded
          //                   ? Icons.keyboard_arrow_up_sharp
          //                   : Icons.keyboard_arrow_down_sharp,
          //               color: AppColors.secondary,
          //             )
          //           ],
          //         ),
          //       )
          //     ],
          //   ),
          // ),
          verticalSpaceMedium,
          const CancellationPolicyWidget(),
          Text(
            "Need any help?",
            style: appTextTheme.bodyMedium?.copyWith(color: AppColors.primary),
          ),
          verticalSpaceRegular,
          const SupportButtonsWidget(),
          verticalSpaceLarge
        ],
      ),
    );
  }

  Widget bookingInfoCard(
      BuildContext context, Widget widget, String title, String body) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        widget,
        horizontalSpaceSmall,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: appTextTheme.bodyMedium
                    ?.copyWith(color: Colors.black, fontSize: kIsWeb ? 14 : 14.sp),
              ),
              verticalSpaceSmall,
              Text(
                body,
                maxLines: 3,
                style: appTextTheme.headlineSmall
                    ?.copyWith(color: AppColors.secondary, fontSize: kIsWeb ? 16 : 16.sp),
              )
            ],
          ),
        )
      ],
    );
  }
}

//dummy write now
class ServiceTimelineCard extends StatelessWidget {
  const ServiceTimelineCard(
      {super.key, this.isComeFromBookingDetailConfirmation = false});
  final bool isComeFromBookingDetailConfirmation;

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> steps = [
      {
        'svgIcon': SvgPaths.whatsapp,
        'title': 'Booking confirmation',
        'description': 'sent via whatsapp',
      },
      {
        'svgIcon': SvgPaths.supportAgent,
        'title': 'Reminder call',
        'description': '3 hours prior to the scheduled booking',
      },
      {
        'svgIcon': SvgPaths.smileIcon,
        'title': 'Follow up',
        'description': 'post task completion to ensure 100% satisfaction',
      }
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: List.generate(steps.length, (index) {
        final step = steps[index];
        final isLast = index == steps.length - 1;
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Column(
              children: [
                CircleAvatar(
                  backgroundColor: const Color(0xFFF2F2F2),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: SvgPicture.asset(
                      step['svgIcon'],
                      width: 20,
                      height: 20,
                      color: AppColors.primary, // Purple color
                    ),
                  ),
                ),
                if (!isLast)
                  Container(
                    width: 2,
                    height: 16,
                    color: Colors.grey.withOpacity(0.3),
                  ),
              ],
            ),
            const SizedBox(width: 12),
            if (!isComeFromBookingDetailConfirmation)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(step['title'],
                        style: appTextTheme.headlineSmall?.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w500,
                            fontSize: kIsWeb ? 14 : 14.sp)),
                    const SizedBox(height: 4),
                    Text(step['description'],
                        style: appTextTheme.headlineSmall?.copyWith(
                          color: AppColors.secondary,
                        )),
                    if (!isLast) const SizedBox(height: 24),
                  ],
                ),
              )
            else
              Expanded(
                child: Row(
                  children: [
                    Text(step['title'],
                        style: appTextTheme.headlineSmall?.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w500,
                            fontSize: kIsWeb ? 14 : 14.sp)),
                    const SizedBox(
                      width: 2,
                    ),
                    Expanded(
                      child: Text(step['description'],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: appTextTheme.headlineSmall?.copyWith(
                            color: AppColors.secondary,
                          )),
                    ),
                    if (!isLast) const SizedBox(height: 24),
                  ],
                ),
              ),
          ],
        );
      }),
    );
  }
}

class TaskDetailsCard extends StatelessWidget {
  const TaskDetailsCard(
      {super.key,
      required this.isPackage,
      required this.packageDetails,
      required this.bookingDetails});
  final bool isPackage;
  final UserPackage? packageDetails;
  final BookingDetailsModel? bookingDetails;

  // Helper method to get package price from pricing breakdown items
  double _getPackagePrice(UserPackage? packageDetails) {
    if (packageDetails?.pricingBreakdown?.items == null) {
      final startingPrice = packageDetails?.package?.startingPrice;
      return startingPrice?.toDouble() ?? 0.0;
    }
    
    // Find the item with type "package"
    final packageItem = packageDetails!.pricingBreakdown!.items!
        .firstWhere(
          (item) => item.type == "package",
          orElse: () => packageDetails.pricingBreakdown!.items!.first,
        );
    
    final amount = packageItem.amount;
    if (amount != null) {
      return amount;
    }
    
    // Fallback to startingPrice
    final startingPrice = packageDetails.package?.startingPrice;
    return startingPrice?.toDouble() ?? 0.0;
  }

  // Helper method to find category icon for a service
  Widget _getCategoryIcon(int? serviceId) {
    if (bookingDetails?.categories == null || serviceId == null) {
      return const Icon(
        Icons.electrical_services_rounded,
        color: Color(0xffD9D9D9),
      );
    }

    // Find category that matches the service ID
    final category = bookingDetails!.categories!.firstWhere(
      (cat) => cat.serviceId == serviceId,
      orElse: () => CategoryDetails(),
    );

    // If category has iconSvg, render it as SVG
    if (category.iconSvg != null && category.iconSvg!.isNotEmpty) {
      return SvgPicture.string(
        category.iconSvg!,
        width: 18,
        height: 18,
        colorFilter: const ColorFilter.mode(
          Color(0xffD9D9D9),
          BlendMode.srcIn,
        ),
        placeholderBuilder: (context) => const Icon(
          Icons.electrical_services_rounded,
          color: Color(0xffD9D9D9),
        ),
      );
    }

    // Fallback to static icon
    return const Icon(
      Icons.electrical_services_rounded,
      color: Color(0xffD9D9D9),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0XFFF2F2F2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Task details",
                style:
                    appTextTheme.bodyMedium?.copyWith(color: AppColors.primary),
              ),
              Text(
                "Booking ID #${isPackage ? packageDetails?.id : bookingDetails?.id.toString()}",
                style: appTextTheme.headlineSmall
                    ?.copyWith(color: AppColors.secondary),
              )
            ],
          ),
          verticalSpaceMedium,
          if (isPackage) ...[
            // Package service display
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.electrical_services_rounded,
                  color: Color(0xffD9D9D9),
                ),
                horizontalSpaceSmall,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        maxLines: 3,
                        overflow: TextOverflow.visible,
                        packageDetails?.package?.name ?? "",
                        style: appTextTheme.titleSmall
                            ?.copyWith(color: AppColors.primary, fontSize: kIsWeb ? 18 : 18.sp),
                      ),
                      verticalSpaceTiny,
                      // Row(
                      //   children: [
                      //     Text(
                      //       packageDetails?.package?.categoryNames
                      //               ?.join(' / ') ??
                      //           '',
                      //       style: appTextTheme.headlineSmall?.copyWith(
                      //         color: const Color(0xFF6A6A6A),
                      //       ),
                      //     ),
                      //     Text(
                      //       ' | ',
                      //       style: appTextTheme.headlineSmall?.copyWith(
                      //         color: const Color(0xFF6A6A6A),
                      //       ),
                      //     ),
                      //     // Text(
                      //     //   packageDetails?.package?.averageServiceDuration !=
                      //     //           null
                      //     //       ? '${packageDetails?.package?.averageServiceDuration} hours'
                      //     //       : 'Multiple services',
                      //     //   style: appTextTheme.headlineSmall?.copyWith(
                      //     //     color: const Color(0xFF6A6A6A),
                      //     //   ),
                      //     // ),
                      //   ],
                      // ),
                    ],
                  ),
                ),
                Text(
                  "₹${AppUtils.formatPrice(_getPackagePrice(packageDetails))}",
                  style: appTextTheme.headlineSmall
                      ?.copyWith(color: AppColors.secondary, fontSize: kIsWeb ? 18 : 18.sp),
                ),
              ],
            ),
          ] else if (bookingDetails != null &&
              bookingDetails?.services != null) ...[
            // Multiple services display for regular bookings
            ...(bookingDetails?.services ?? []).asMap().entries.map((entry) {
              final index = entry.key;
              final service = entry.value;
              final isLast = index == (bookingDetails?.services?.length ?? 0) - 1;

              return Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _getCategoryIcon(service.id),
                      horizontalSpaceSmall,
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              maxLines: 3,
                              overflow: TextOverflow.visible,
                              service.name ?? 'Electrical Service',
                              style: appTextTheme.titleSmall?.copyWith(
                                  color: AppColors.primary, fontSize: kIsWeb ? 18 : 18.sp),
                            ),
                            verticalSpaceTiny,
                            Row(
                              children: [
                                Text(
                                  'Service',
                                  style: appTextTheme.headlineSmall?.copyWith(
                                    color: const Color(0xFF6A6A6A),
                                  ),
                                ),
                                Text(
                                  ' | ',
                                  style: appTextTheme.headlineSmall?.copyWith(
                                    color: const Color(0xFF6A6A6A),
                                  ),
                                ),
                                Text(
                                  AppUtils.formatDuration(service.avgDuration),
                                  style: appTextTheme.headlineSmall?.copyWith(
                                    color: const Color(0xFF6A6A6A),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '₹${bookingDetails?.pricingBreakdown?.total?.toInt() ?? 250}',
                        style: appTextTheme.headlineSmall?.copyWith(
                            color: AppColors.secondary, fontSize: kIsWeb ? 18 : 18.sp),
                      ),
                    ],
                  ),
                  if (!isLast) ...[
                    verticalSpaceSmall,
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
            // Add note about service duration
            verticalSpaceSmall,
            Text(
              "Please note: Your booking includes 1 hour of service. If the task requires more time, our taskman will inform you in advance, and you can settle any additional charges at that point.",
              style: appTextTheme.headlineSmall?.copyWith(
                color: AppColors.secondary,
                fontSize: kIsWeb ? 14 : 14.sp,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
