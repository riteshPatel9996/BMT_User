import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/app_utiles.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/symmetric_padding.dart';
import 'package:bookmytask/feature/home/widgets/top_nav_bar_web.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/booking_details_web.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/widgets/profile_sub_header_widget.dart';
import 'package:bookmytask/feature/profile/widgets/contact_details_widget.dart';
import 'package:bookmytask/feature/service/web_widgets/bmt_assurance.dart';
import 'package:bookmytask/feature/task/models/booking_model.dart';
import 'package:bookmytask/feature/task/models/user_package.dart';
import 'package:bookmytask/feature/task/providers/fetch_booking_confirmed.dart';
import 'package:bookmytask/feature/task/screens/Booking_confirmed_screen.dart';
import 'package:bookmytask/feature/task/widgets/cancellation_policy_widget.dart';
import 'package:bookmytask/feature/user/model/address_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:auto_route/auto_route.dart';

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
        ref.watch(bookingConfirmedProvider(widget.bookingId ?? 0));
    final packageBookingConfirmDetails =
        ref.watch(packageBookingConfirmedProvider(widget.bookingId ?? 0));
    final isDesktop = ResponsiveBreakpoints.of(context).largerThan(TABLET);

    // Debug logging for package data
    if (widget.isPackage) {
      packageBookingConfirmDetails.whenData((data) {
        print('🔍 Package data received: ${data.toJson()}');
        print(
            '🔍 Package pricing breakdown: ${data.pricingBreakdown?.toJson()}');
      });
    }

    return PopScope(
      canPop: false,
      child: isDesktop
          ? Scaffold(
              body: SingleChildScrollView(
                child: widget.isPackage
                    ? packageBookingConfirmDetails.when(
                        data: (details) {
                          return bookingBody(
                              isComeFromBookingDetailConfirmation:
                                  widget.isComeFromBookingDetailConfirmation,
                              context: context,
                              isPackage: true,
                              packageDetails: details);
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
    BookingModel? bookingDetails,
    UserPackage? packageDetails,
    required bool isComeFromBookingDetailConfirmation,
  }) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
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
                        borderRadius: BorderRadius.circular(10),
                        image: const DecorationImage(
                          image: AssetImage(AppPaths.appRunningPic),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    verticalSpaceMedium,
                    Row(
                      children: [
                        SvgPicture.asset(
                          SvgPaths.logo,
                          color: const Color(0xffFF9800),
                          height: 45,
                          width: 45,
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
                        bookingDetails: bookingDetails!,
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
                    BmtAssuranceSection(
                      bookingDetails: bookingDetails,
                      userPackage: packageDetails,
                      isComeFromBookingDetailConfirmation:
                          isComeFromBookingDetailConfirmation,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _getPackageTotal(UserPackage? packageDetails) {
    if (packageDetails?.pricingBreakdown?.total != null) {
      return packageDetails!.pricingBreakdown!.total!.toString();
    } else if (packageDetails?.package?.startingPrice != null) {
      return packageDetails!.package!.startingPrice!.toString();
    } else {
      return '0';
    }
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
