import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/home/widgets/top_nav_bar_web.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/booking_details_web.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/widgets/profile_sub_header_widget.dart';
import 'package:bookmytask/feature/profile/widgets/contact_details_widget.dart';
import 'package:bookmytask/feature/task/models/user_package.dart';
import 'package:bookmytask/feature/task/providers/fetch_booking_confirmed.dart';
import 'package:bookmytask/feature/task/screens/Booking_confirmed_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:responsive_framework/responsive_framework.dart';
// Add these imports for the new data source
import 'package:bookmytask/feature/profile/provider/get_user_service_bookings_provider.dart';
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
    BookingDetailsModel? bookingDetails,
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
                        bookingDetails: bookingDetails,
                        isComeFromBookingDetailConfirmation:
                            widget.isComeFromBookingDetailConfirmation,
                      ),
                    verticalSpaceMedium,
                    Row(
                      children: [
                         Expanded(
                          child: SupportButton(
                              icon: SvgPaths.whatsapp, text: "Whatsapp us"),
                        ),
                        horizontalSpaceSuperTiny,
                         Expanded(
                          child: SupportButton(
                              icon: SvgPaths.call, text: "1800 3000 5149"),
                        ),
                        horizontalSpaceSuperTiny,
                         Expanded(
                          child: SupportButton(
                              icon: SvgPaths.chat_bubble,
                              text: "24 x 7 Chat Support"),
                        ),
                      ],
                    ),
                    verticalSpaceMedium,
                    BmtAssuranceSectionWeb(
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
                            '${packageDetails?.package?.averageServiceDuration.toString() ?? ""} hour',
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
          ] else if (bookingDetails != null && bookingDetails!.services != null) ...[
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
                      ),
                      horizontalSpaceSmall,
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              maxLines: 3,
                              overflow: TextOverflow.visible,
                              service.name ?? 'Electrical Service',
                              style: appTextTheme.titleSmall
                                  ?.copyWith(color: AppColors.primary, fontSize: 18),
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
                                  '${service.avgDuration ?? 1} hour',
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
                        style: appTextTheme.headlineSmall
                            ?.copyWith(color: AppColors.secondary, fontSize: 18),
                      ),
                    ],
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
            // Add note about service duration
            verticalSpaceSmall,
            Text(
              "Please note: Your booking includes 1 hour of service. If the task requires more time, our taskman will inform you in advance, and you can settle any additional charges at that point.",
              style: appTextTheme.headlineSmall?.copyWith(
                color: AppColors.secondary,
                fontSize: 14,
              ),
            ),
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

class BmtAssuranceSectionWeb extends StatelessWidget {
  const BmtAssuranceSectionWeb(
      {super.key,
      this.isComeFromBookingDetailConfirmation = false,
      this.bookingDetails,
      this.userPackage});
  final bool isComeFromBookingDetailConfirmation;
  final BookingDetailsModel? bookingDetails;
  final UserPackage? userPackage;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: AppColors.primary),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("BMT assurance", style: appTextTheme.titleMedium),
              verticalSpaceMedium,
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        _buildAssuranceItem(SvgPaths.eventAvailableIcon,
                            "30 days service warranty*"),
                        verticalSpaceRegular,
                        _buildAssuranceItem(
                            SvgPaths.familyStarIcon, "100% task satisfaction"),
                        verticalSpaceRegular,
                        _buildAssuranceItem(
                            SvgPaths.currencyRupeeIcon, "Transparent pricing"),
                      ],
                    ),
                  ),
                  horizontalSpaceMedium,
                  Expanded(
                    child: Column(
                      children: [
                        _buildAssuranceItem(
                            SvgPaths.taskInsuranceIcon, "Task insurance*"),
                        verticalSpaceRegular,
                        _buildAssuranceItem(SvgPaths.verifiedBySecurity,
                            "Verified by Securitas"),
                        verticalSpaceRegular,
                        _buildAssuranceItem(SvgPaths.secureBookingProcessIcon,
                            "Secure booking process"),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
        verticalSpaceTiny,
        Align(
          alignment: Alignment.bottomRight,
          child: Text(
            "*Term and conditions apply",
            style: appTextTheme.bodySmall?.copyWith(
              color: const Color(0xff6A6A6A),
              fontSize: 12,
            ),
          ),
        ),
        const SizedBox(
          height: 24,
        ),
        // For now, we'll use a simplified version without the BmtAssuranceWidget
        // since it expects BookingModel
        const SizedBox(
          height: 24,
        ),
        Text(
          "Cancellation & reschedule policy",
          style: appTextTheme.bodyMedium?.copyWith(color: Color(0xff6A6A6A)),
        ),
        const SizedBox(
          height: 24,
        ),
        Text(
          "You can cancel or reschedule for free if you do it more than 3 hours before the service or if a task man hasn't been assigned yet. If not, a fee will apply.",
          style: appTextTheme.bodySmall?.copyWith(
            color: const Color(0xff6A6A6A),
          ),
        ),
      ],
    );
  }

  Widget _buildAssuranceItem(String iconPath, String text) {
    return Row(
      children: [
        SvgPicture.asset(
          iconPath,
          width: 24,
          height: 24,
          color: AppColors.primary,
        ),
        horizontalSpaceSmall,
        Expanded(
          child: Text(
            text,
            style: appTextTheme.bodySmall?.copyWith(
              color: const Color(0xff6A6A6A),
            ),
          ),
        ),
      ],
    );
  }
}
