import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/home/widgets/top_nav_bar_web.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/booking_details_web.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/widgets/profile_sub_header_widget.dart';
import 'package:bookmytask/feature/profile/widgets/contact_details_widget.dart';
import 'package:bookmytask/feature/task/models/user_package.dart';
import 'package:bookmytask/feature/task/screens/Booking_confirmed_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:responsive_framework/responsive_framework.dart';
// Add these imports for the new data source
import 'package:bookmytask/feature/profile/provider/get_user_service_bookings_provider.dart';
import 'package:bookmytask/feature/profile/provider/get_user_package_bookings_provider.dart';
import 'package:bookmytask/feature/profile/model/booking_detail_model.dart';

class WebBookingConfirmationScreen extends ConsumerStatefulWidget {
  const WebBookingConfirmationScreen({
    this.isComeFromBookingDetailConfirmation = false,
    required this.bookingId,
    required this.isPackage,
    super.key,
  });
  final bool isComeFromBookingDetailConfirmation;
  final int? bookingId;
  final bool isPackage;

  @override
  ConsumerState<WebBookingConfirmationScreen> createState() =>
      _WebBookingConfirmationScreenState();
}

class _WebBookingConfirmationScreenState
    extends ConsumerState<WebBookingConfirmationScreen> {
  @override
  Widget build(BuildContext context) {
    final bookingConfirmDetails =
        ref.watch(getServiceBookingDetailsProvider(widget.bookingId ?? 0));
    final packageBookingConfirmDetails =
        ref.watch(getPackageBookingDetailsProvider(widget.bookingId ?? 0));
    final isDesktop = ResponsiveBreakpoints.of(context).largerThan(TABLET);

    // Debug logging for package data
    if (widget.isPackage) {
      packageBookingConfirmDetails.whenData((packageDetails) {
        print('🔍 Package data received: ${packageDetails.toJson()}');
        print('🔍 Package pricing breakdown: ${packageDetails.pricingBreakdown?.toJson()}');
      });
    }

    return PopScope(
      canPop: false,
      child: isDesktop
          ? Scaffold(
              body: SingleChildScrollView(
                child: widget.isPackage
                    ? packageBookingConfirmDetails.when(
                        data: (packageDetails) {
                          if (packageDetails.packageBooking == null) {
                            return const Center(
                              child: Text('No package booking details found.'),
                            );
                          }
                          
                          // Create a UserPackage object from the parsed data
                          final userPackage = UserPackage(
                            id: packageDetails.packageBooking?.id,
                            createdAt: packageDetails.packageBooking?.createdAt,
                            updatedAt: packageDetails.packageBooking?.updatedAt,
                            userId: packageDetails.packageBooking?.userId,
                            packageId: packageDetails.packageBooking?.packageId,
                            primaryTotal: packageDetails.packageBooking?.primaryTotal,
                            primaryUsed: packageDetails.packageBooking?.primaryUsed,
                            primaryUnit: packageDetails.packageBooking?.primaryUnit,
                            secondaryTotal: packageDetails.packageBooking?.secondaryTotal,
                            secondaryUsed: packageDetails.packageBooking?.secondaryUsed,
                            secondaryUnit: packageDetails.packageBooking?.secondaryUnit,
                            isActive: packageDetails.packageBooking?.isActive,
                            selectedServiceOptionId: packageDetails.packageBooking?.selectedServiceOptionId,
                            razorpayOrderId: packageDetails.packageBooking?.razorpayOrderId,
                            razorpayPaymentId: packageDetails.packageBooking?.razorpayPaymentId,
                            status: packageDetails.packageBooking?.status,
                            intendedWalletDeduction: packageDetails.packageBooking?.intendedWalletDeduction,
                            categoryId: packageDetails.packageBooking?.categoryId,
                            planId: packageDetails.packageBooking?.planId,
                            expiryAt: packageDetails.expiryOn,
                            pricingBreakdown: packageDetails.pricingBreakdown,
                            package: packageDetails.package != null ? Package(
                              id: packageDetails.package?.id,
                              name: packageDetails.package?.name,
                              description: packageDetails.package?.description,
                              packageType: packageDetails.package?.packageType,
                              servingCategories: packageDetails.package?.servingCategories?.map((cat) => 
                                ServingCategory(
                                  id: cat.id,
                                  name: cat.name,
                                  description: cat.description,
                                )
                              ).toList(),
                            ) : null,
                          );
                          
                          return bookingBody(
                              isComeFromBookingDetailConfirmation:
                                  widget.isComeFromBookingDetailConfirmation,
                              context: context,
                              isPackage: true,
                              packageDetails: userPackage);
                        },
                        error: (er, st) => Text(er.toString()),
                        loading: () =>
                            const Center(child: CircularProgressIndicator()))
                    : bookingConfirmDetails.when(
                        data: (details) {
                          return bookingBody(
                              context: context,
                              isComeFromBookingDetailConfirmation:
                                  widget.isComeFromBookingDetailConfirmation,
                              isPackage: false,
                              bookingDetails: details);
                        },
                        error: (er, st) => Text(er.toString()),
                        loading: () =>
                            const Center(child: CircularProgressIndicator())),
              ),
            )
          : BookingConfirmationContent(
              bookingId: widget.bookingId,
              isPackage: widget.isPackage,
            ),
    );
  }

  Widget bookingBody({
    required BuildContext context,
    required bool isPackage,
    BookingDetailsModel? bookingDetails,
    UserPackage? packageDetails,
    required bool isComeFromBookingDetailConfirmation,
  }) {
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const TopNavBarWeb(),
        verticalSpaceMediumLarge,
        const ProfileSubHeaderCommon(),
        verticalSpaceMediumLarge,
        Padding(
          padding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 121.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      height: 290,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        image: const DecorationImage(
                          image: AssetImage(AppPaths.appRunningPic),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    verticalSpaceMediumLarge,
                    Row(
                      children: [
                        SvgPicture.asset(
                          SvgPaths.logo,
                          color: const Color(0xffFF9800),
                          height: 55,
                          width: 55,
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
                              style: appTextTheme.bodySmall?.copyWith(
                                  color: AppColors.secondary, fontSize: 18),
                            ),
                          ],
                        )
                      ],
                    ),
                    verticalSpaceMedium,
                    const Divider(color: AppColors.secondary),
                    verticalSpaceMedium,
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          "What's next?",
                          style: appTextTheme.titleMedium,
                        ),
                        horizontalSpaceMedium,
                        const ServiceProcessScreen(
                          isComeFromBookingDetailConfirmation: true,
                        ),
                      ],
                    ),
                    verticalSpaceMedium,
                    const ClubCard(),
                  ],
                ),
              ),
              horizontalSpaceLarge,
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TaskDetailsCard(
                      isPackage: widget.isPackage,
                      packageDetails: packageDetails,
                      bookingDetails: bookingDetails,
                    ),
                    verticalSpaceMedium,
                    if (bookingDetails != null && !widget.isPackage)
                      BookedForSection(
                        bookingDetails: bookingDetails,
                        isComeFromBookingDetailConfirmation:
                            widget.isComeFromBookingDetailConfirmation,
                      ),
                    verticalSpaceMedium,
                    Row(
                      children: [
                        const Expanded(
                          child: SupportButton(
                              icon: SvgPaths.whatsapp, text: "Whatsapp us"),
                        ),
                        horizontalSpaceSuperTiny,
                        const Expanded(
                          child: SupportButton(
                              icon: SvgPaths.call, text: "1800 3000 5149"),
                        ),
                        horizontalSpaceSuperTiny,
                        const Expanded(
                          child: SupportButton(
                              icon: SvgPaths.chat_bubble,
                              text: "24 x 7 Chat Support"),
                        ),
                      ],
                    ),
                    verticalSpaceMedium,
                    if (widget.isPackage)
                      PaymentDetailsCard(
                        packageDetails: packageDetails,
                      ),
                    verticalSpaceMedium,
                    BmtAssuranceSection(
                      userPackage: packageDetails,
                      bookingDetails: bookingDetails,
                      isComeFromBookingDetailConfirmation:
                          isComeFromBookingDetailConfirmation,
                    )
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class TaskDetailsCard extends StatelessWidget {
  const TaskDetailsCard(
      {super.key,
      required this.isPackage,
      this.description = false,
      required this.packageDetails,
      required this.bookingDetails});
  final bool isPackage;
  final UserPackage? packageDetails;
  final BookingDetailsModel? bookingDetails;
  final bool? description;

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
                    appTextTheme.titleMedium?.copyWith(color: AppColors.primary),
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
                            ?.copyWith(color: AppColors.primary, fontSize: 18),
                      ),
                      verticalSpaceTiny,
                      Row(
                        children: [
                          Text(
                            packageDetails?.package?.categoryNames
                                    ?.join(' / ') ??
                                '',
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
                            packageDetails?.package?.averageServiceDuration != null 
                                ? '${packageDetails!.package!.averageServiceDuration} hours'
                                : 'Multiple services',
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
                  "₹${packageDetails?.package?.startingPrice}",
                  style: appTextTheme.headlineSmall
                      ?.copyWith(color: AppColors.secondary, fontSize: 18),
                ),
              ],
            ),
          ] else if (bookingDetails != null &&
              bookingDetails!.services != null) ...[
            // Multiple services display for regular bookings
            ...bookingDetails!.services!.asMap().entries.map((entry) {
              final index = entry.key;
              final service = entry.value;
              final isLast = index == bookingDetails!.services!.length - 1;
              return Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.electrical_services_rounded,
                        color: Color(0xffD9D9D9),
                        size: 32,
                      ),
                      horizontalSpaceSmall,
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  bookingDetails?.categories?.isNotEmpty == true
                                      ? bookingDetails?.categories![0].name ??
                                          ''
                                      : '',
                                  style: appTextTheme.titleSmall?.copyWith(
                                      color: Colors.black, fontSize: 16),
                                ),
                                Text(
                                  '₹${service.amountPaid ?? 0}',
                                  style: appTextTheme.bodySmall
                                      ?.copyWith(color: AppColors.secondary),
                                ),
                              ],
                            ),
                            verticalSpaceSmall,
                            Row(
                              children: [
                                Text(
                                  service.name ?? '',
                                  style: appTextTheme.headlineSmall?.copyWith(
                                    color: const Color(0xFF6A6A6A),
                                  ),
                                ),
                                horizontalSpaceSmall,
                                Text(
                                  ' | ',
                                  style: appTextTheme.headlineSmall?.copyWith(
                                    color: AppColors.thirdColor,
                                  ),
                                ),
                                horizontalSpaceSmall,
                                Text(
                                  service.avgDuration == 0
                                      ? '30 minutes'
                                      : '${service.avgDuration ?? 1} hour',
                                  style: appTextTheme.headlineSmall?.copyWith(
                                    color: const Color(0xFF6A6A6A),
                                  ),
                                ),
                              ],
                            ),
                            verticalSpaceSmall,
                            Column(
                              children: [
                                ...bookingDetails?.addons?.map((addon) {
                                      if (addon.addons?.serviceId ==
                                          service.id) {
                                        return Column(
                                          children: [
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Text(
                                                  addon.addons?.name ?? '',
                                                  style: appTextTheme.bodySmall
                                                      ?.copyWith(
                                                    color: AppColors.secondary,
                                                  ),
                                                ),
                                                Text(
                                                  addon.amountPaid.toString() ==
                                                          "0"
                                                      ? "Free"
                                                      : "₹${addon.amountPaid.toString()}",
                                                  style: appTextTheme.bodySmall
                                                      ?.copyWith(
                                                    color: AppColors.secondary,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            verticalSpaceSmall,
                                          ],
                                        );
                                      }
                                      return const SizedBox.shrink();
                                    }) ??
                                    [],
                              ],
                            )
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (!isLast) ...[
                    verticalSpaceRegular,
                    const Divider(
                      height: 1,
                      thickness: 1,
                      color: Color(0xFFE0E0E0),
                    ),
                    verticalSpaceRegular,
                  ],
                ],
              );
            }).toList(),
            // Add note about service duration
          ],
        ],
      ),
    );
  }
}

//dummy write now
class ServiceProcessScreen extends StatelessWidget {
  const ServiceProcessScreen(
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

    return Expanded(
      child: ListView.builder(
        shrinkWrap: true,
        itemCount: steps.length,
        itemBuilder: (context, index) {
          final step = steps[index];
          final isLast = index == steps.length - 1;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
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
              Expanded(
                child: Column(
                  children: [
                    Row(
                      children: [
                        Text(step['title'],
                            style: appTextTheme.headlineSmall?.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w500,
                                fontSize: 14)),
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
                    if (!isLast) verticalSpaceRegular,
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class PaymentDetailsCard extends StatefulWidget {
  const PaymentDetailsCard({
    super.key,
    required this.packageDetails,
  });
  
  final UserPackage? packageDetails;

  @override
  State<PaymentDetailsCard> createState() => _PaymentDetailsCardState();
}

class _PaymentDetailsCardState extends State<PaymentDetailsCard> {
  bool _isExpanded = false;
  
  @override
  Widget build(BuildContext context) {
    final isMembershipDiscountPackage = widget.packageDetails?.pricingBreakdown?.items?.any((item) => item.isMembershipDiscount == true) ?? false;
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0XFFF2F2F2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Payment details",
            style: appTextTheme.bodyMedium
                ?.copyWith(color: AppColors.primary),
          ),
          verticalSpaceRegular,
          (widget.packageDetails?.pricingBreakdown?.discountTotal !=
                  null &&
              widget.packageDetails!.pricingBreakdown!.discountTotal! >
                  0)
              ? Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    gradient: isMembershipDiscountPackage
                        ? const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                                Color(0xff61007D),
                                Color(0xffB000E3),
                              ])
                        : null,
                    color: isMembershipDiscountPackage
                        ? null
                        : Colors.grey[300],
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Text(
                    isMembershipDiscountPackage
                        ? "You saved ₹${widget.packageDetails?.pricingBreakdown?.discountTotal?.toStringAsFixed(0)} with BMT club! "
                        : "You saved ₹${widget.packageDetails?.pricingBreakdown?.discountTotal}! ",
                    style: appTextTheme.titleSmall?.copyWith(
                        fontSize: 15,
                        decorationColor: const Color(0xFFF8AF3C),
                        color: isMembershipDiscountPackage
                            ? null
                            : Colors.black87,
                        foreground: isMembershipDiscountPackage
                            ? (Paint()
                              ..shader = const LinearGradient(
                                colors: [
                                  Color(0xFFFFEA75),
                                  Color(0xFFFEE66C),
                                  Color(0xFFFDD84E),
                                  Color(0xFFF8AF3C),
                                  Color(0xFFBD7611),
                                ],
                                stops: [0.0, 0.25, 0.5, 0.75, 1.0],
                              ).createShader(
                                const Rect.fromLTWH(
                                    0.0, 0.0, 230.0, 50.0),
                              ))
                            : null),
                  ))
              : const SizedBox.shrink(),
          verticalSpaceSmall,
          Row(
            children: [
              SvgPicture.asset(SvgPaths.pay),
              horizontalSpaceSmall,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Payment mode",
                    style: appTextTheme.titleSmall
                        ?.copyWith(color: Colors.black, fontSize: 14),
                  ),
                  verticalSpaceSmall,
                  Text(
                    "Amazon pay wallet | ₹${widget.packageDetails?.pricingBreakdown?.toPay}",
                    style: appTextTheme.headlineSmall?.copyWith(
                      color: const Color(0xff6A6A6A),
                    ),
                  ),
                ],
              )
            ],
          ),
          const Divider(),
          if (_isExpanded)
            Column(
              children: [
                verticalSpaceRegular,
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total of all tasks',
                      style: appTextTheme.bodySmall?.copyWith(
                        color: Colors.black,
                      ),
                    ),
                    Text(
                      '₹ ${widget.packageDetails?.pricingBreakdown?.subtotal?.toStringAsFixed(0)}',
                      style: appTextTheme.bodySmall?.copyWith(
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
                verticalSpaceSmall,
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Taxes',
                      style: appTextTheme.bodySmall?.copyWith(
                        color: Colors.black,
                      ),
                    ),
                    Text(
                      '₹ ${widget.packageDetails?.pricingBreakdown?.taxes?.toStringAsFixed(0)}',
                      style: appTextTheme.bodySmall?.copyWith(
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
                verticalSpaceSmall,
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                        isMembershipDiscountPackage
                            ? 'BMT Club discount'
                            : 'General discount',
                        style: appTextTheme.titleSmall),
                    Text(
                        '- ₹ ${widget.packageDetails?.pricingBreakdown?.discountTotal?.toStringAsFixed(0)}',
                        style: appTextTheme.titleSmall),
                  ],
                ),
                verticalSpaceSmall,
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('BMT Wallet Balance',
                        style: appTextTheme.titleSmall),
                    Text(
                        (widget.packageDetails?.pricingBreakdown
                                        ?.walletDeduction !=
                                    null &&
                                widget.packageDetails!.pricingBreakdown!
                                        .walletDeduction! >
                                    0
                            ? '- ₹ ${widget.packageDetails?.pricingBreakdown?.walletDeduction?.toStringAsFixed(0)}'
                            : '₹ ${widget.packageDetails?.pricingBreakdown?.walletDeduction?.toStringAsFixed(0) ?? '0'}'),
                        style: appTextTheme.titleSmall),
                  ],
                ),
                verticalSpaceSmall,
                const Divider(
                  color: AppColors.secondary,
                ),
              ],
            ),
          InkWell(
            onTap: () {
              setState(() {
                _isExpanded = !_isExpanded;
              });
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text(
                  "To pay",
                  style: appTextTheme.titleSmall
                      ?.copyWith(color: Colors.black),
                ),
                const Spacer(),
                Text(
                  "₹ ${widget.packageDetails?.pricingBreakdown?.toPay}",
                  style: appTextTheme.titleSmall
                      ?.copyWith(color: Colors.black),
                ),
                horizontalSpaceTiny,
                Icon(
                  _isExpanded
                      ? Icons.keyboard_arrow_up_sharp
                      : Icons.keyboard_arrow_down_sharp,
                  color: AppColors.secondary,
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}
