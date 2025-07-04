import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/app_utiles.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/home/widgets/top_nav_bar_web.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/booking_details_web.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/widgets/profile_sub_header_widget.dart';
import 'package:bookmytask/feature/profile/widgets/contact_details_widget.dart';
import 'package:bookmytask/feature/task/models/booking_model.dart';
import 'package:bookmytask/feature/task/models/user_package.dart';
import 'package:bookmytask/feature/task/providers/fetch_booking_confirmed.dart';
import 'package:bookmytask/feature/task/screens/Booking_confirmed_screen.dart';
import 'package:bookmytask/feature/user/model/address_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:responsive_framework/responsive_framework.dart';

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

    return isDesktop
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

  Widget _buildTimelineCard() {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: Color(0xFFE0E0E0)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.check_circle, color: AppColors.primary),
                horizontalSpaceSmall,
                Text(
                  "Booking confirmation",
                  style: appTextTheme.bodyMedium
                      ?.copyWith(fontWeight: FontWeight.w500),
                ),
                horizontalSpaceSmall,
                Text(
                  "sent via whatsapp",
                  style: appTextTheme.bodySmall
                      ?.copyWith(color: AppColors.secondary),
                ),
              ],
            ),
            verticalSpaceMedium,
            Row(
              children: [
                const Icon(Icons.access_time, color: AppColors.primary),
                horizontalSpaceSmall,
                Text(
                  "Reminder call",
                  style: appTextTheme.bodyMedium
                      ?.copyWith(fontWeight: FontWeight.w500),
                ),
                horizontalSpaceSmall,
                Text(
                  "3 hours prior to the scheduled booking",
                  style: appTextTheme.bodySmall
                      ?.copyWith(color: AppColors.secondary),
                ),
              ],
            ),
            verticalSpaceMedium,
            Row(
              children: [
                const Icon(Icons.thumb_up, color: AppColors.primary),
                horizontalSpaceSmall,
                Text(
                  "Follow up",
                  style: appTextTheme.bodyMedium
                      ?.copyWith(fontWeight: FontWeight.w500),
                ),
                horizontalSpaceSmall,
                Text(
                  "post task completion to ensure 100% satisfaction",
                  style: appTextTheme.bodySmall
                      ?.copyWith(color: AppColors.secondary),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildClubMembershipCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                "BookMyTask",
                style: appTextTheme.titleMedium?.copyWith(color: Colors.white),
              ),
              const SizedBox(width: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFD700),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  "CLUB",
                  style: appTextTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          verticalSpaceSmall,
          Text(
            "Welcome to the club! Enjoy 32+ exclusive benefits, all yours to enjoy",
            style: appTextTheme.bodyMedium?.copyWith(color: Colors.white),
          ),
          verticalSpaceMedium,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(
              6,
              (index) => Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.star, color: Colors.white),
              ),
            ),
          ),
          verticalSpaceMedium,
          TextButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.arrow_forward, color: Colors.white),
            label: Text(
              "Explore benefits",
              style: appTextTheme.bodyMedium?.copyWith(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskDetailsCard(bool isPackage, BookingModel? bookingDetails,
      UserPackage? packageDetails) {
    return Card(
      elevation: 0,
      color: const Color(0xFFF2F2F2),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Task details",
                  style: appTextTheme.bodyMedium
                      ?.copyWith(color: AppColors.primary),
                ),
                Text(
                  "Booking ID #${isPackage ? packageDetails?.id : bookingDetails?.id.toString()}",
                  style: appTextTheme.headlineSmall
                      ?.copyWith(color: AppColors.secondary),
                ),
              ],
            ),
            verticalSpaceMedium,
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 2, // Showing 2 services as in the image
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: Row(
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
                              isPackage
                                  ? packageDetails?.package?.name ??
                                      "Electrical Service"
                                  : bookingDetails?.service?.name ??
                                      'Electrical Service',
                              style: appTextTheme.titleSmall?.copyWith(
                                color: AppColors.primary,
                                fontSize: 18,
                              ),
                            ),
                            verticalSpaceTiny,
                            Row(
                              children: [
                                Text(
                                  isPackage
                                      ? packageDetails?.package?.categoryNames
                                              ?.join(' / ') ??
                                          'Inspection visit'
                                      : bookingDetails?.service?.type ??
                                          'Inspection visit',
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
                                  isPackage
                                      ? '${packageDetails?.package?.averageServiceDuration.toString() ?? "1"} hour'
                                      : '1 hour',
                                  style: appTextTheme.headlineSmall?.copyWith(
                                    color: const Color(0xFF6A6A6A),
                                  ),
                                ),
                              ],
                            ),
                            verticalSpaceTiny,
                            TextButton(
                              onPressed: () {},
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: const Size(0, 0),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: Text(
                                "Edit Add-ons",
                                style: appTextTheme.bodySmall?.copyWith(
                                  color: AppColors.primary,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        "₹ 500",
                        style: appTextTheme.titleSmall?.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBookedForCard(BookingModel? bookingDetails) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: Color(0xFFE0E0E0)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Booked for", style: appTextTheme.titleMedium),
            verticalSpaceMedium,
            Row(
              children: [
                const Icon(Icons.person_outline, color: AppColors.secondary),
                horizontalSpaceSmall,
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Contact details",
                      style: appTextTheme.bodySmall?.copyWith(
                        color: AppColors.secondary,
                      ),
                    ),
                    Text(
                      bookingDetails?.name ?? "Abhishek Chaturvedi",
                      style: appTextTheme.bodyMedium,
                    ),
                  ],
                ),
                const Spacer(),
                Text(
                  bookingDetails?.phone ?? "+91 93819 73928",
                  style: appTextTheme.bodyMedium,
                ),
              ],
            ),
            verticalSpaceMedium,
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.location_on_outlined,
                    color: AppColors.secondary),
                horizontalSpaceSmall,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Address",
                        style: appTextTheme.bodySmall?.copyWith(
                          color: AppColors.secondary,
                        ),
                      ),
                      Text(
                        bookingDetails?.address?.addressName ?? "Home",
                        style: appTextTheme.bodyMedium,
                      ),
                      Text(
                        AppUtils.formatAddress(
                            bookingDetails?.address ?? AddressModel()),
                        style: appTextTheme.bodySmall?.copyWith(
                          color: AppColors.secondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskScheduleCard(BookingModel? bookingDetails) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: Color(0xFFE0E0E0)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            const Icon(Icons.calendar_today, color: AppColors.secondary),
            horizontalSpaceSmall,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Task scheduled for",
                  style: appTextTheme.bodySmall?.copyWith(
                    color: AppColors.secondary,
                  ),
                ),
                Text(
                  "2:00 PM",
                  style: appTextTheme.bodyMedium,
                ),
              ],
            ),
            const Spacer(),
            Text(
              "Wed, July 24",
              style: appTextTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoteForTaskManCard() {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: Color(0xFFE0E0E0)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.note_alt_outlined, color: AppColors.secondary),
                horizontalSpaceSmall,
                Text(
                  "Note for the task man",
                  style: appTextTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            verticalSpaceSmall,
            Text(
              "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Nunc vulputate libero et velit interdum, ac aliquet odio mattis. Class aptent taciti sociosqu ad litora torquent per conubia nostra, per inceptos himenaeos.",
              style: appTextTheme.bodySmall?.copyWith(
                color: AppColors.secondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentDetailsCard(BookingModel? bookingDetails) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: Color(0xFFE0E0E0)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Payment details",
              style: appTextTheme.titleSmall?.copyWith(
                color: AppColors.primary,
              ),
            ),
            verticalSpaceMedium,
            Row(
              children: [
                const Icon(Icons.payment, color: AppColors.secondary),
                horizontalSpaceSmall,
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Payment mode",
                      style: appTextTheme.bodySmall?.copyWith(
                        color: AppColors.secondary,
                      ),
                    ),
                    Text(
                      "Amazon pay wallet",
                      style: appTextTheme.bodyMedium,
                    ),
                  ],
                ),
                const Spacer(),
                Text(
                  "₹213.23",
                  style: appTextTheme.bodyMedium,
                ),
              ],
            ),
            verticalSpaceMedium,
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFFE0E0E0)),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "To Pay",
                    style: appTextTheme.bodyMedium,
                  ),
                  const Icon(Icons.keyboard_arrow_down),
                ],
              ),
            ),
            verticalSpaceMedium,
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Total",
                  style: appTextTheme.bodyMedium,
                ),
                Text(
                  "₹ 500",
                  style: appTextTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCancellationPolicy() {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: Color(0xFFE0E0E0)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Cancellation & reschedule policy",
              style: appTextTheme.titleSmall?.copyWith(
                color: AppColors.primary,
              ),
            ),
            verticalSpaceSmall,
            Text(
              "You can cancel or reschedule for free if you do it more than 3 hours before the service or if a task man hasn't been assigned yet. If not, a fee will apply.",
              style: appTextTheme.bodySmall?.copyWith(
                color: AppColors.secondary,
              ),
            ),
            verticalSpaceSmall,
            TextButton(
              onPressed: () {},
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(0, 0),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                "Learn more",
                style: appTextTheme.bodySmall?.copyWith(
                  color: AppColors.primary,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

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
