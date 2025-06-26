import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/app_utiles.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/widgets/profile_sub_header_widget.dart';
import 'package:bookmytask/feature/task/models/booking_model.dart';
import 'package:bookmytask/feature/task/models/service_price_breakdown.dart';
import 'package:bookmytask/feature/user/model/address_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../home/widgets/top_nav_bar_web.dart';
import '../../widgets/contact_details_widget.dart';

class BookingDetailsWeb extends StatelessWidget {
  const BookingDetailsWeb({super.key});

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
    return Scaffold(
      backgroundColor: Colors.white,
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Column(
            children: [
              const TopNavBarWeb(),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      verticalSpaceSemiLarge,
                      const ProfileSubHeaderCommon(),
                      BookingDetailsBody(
                        maxWidth: constraints.maxWidth,
                      )
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class BookingDetailsBody extends StatefulWidget {
  BookingDetailsBody({required this.maxWidth, this.bookingDetails, super.key});
  final BookingModel? bookingDetails;
  double maxWidth;

  @override
  State<BookingDetailsBody> createState() => _BookingDetailsBodyState();
}

class _BookingDetailsBodyState extends State<BookingDetailsBody> {
  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
    final isSmallScreen = widget.maxWidth < 768;
    final isMediumScreen = widget.maxWidth < 1024;
    final contentWidth =isSmallScreen ? widget.maxWidth : widget.maxWidth * 0.85;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isSmallScreen ? 12 : 121.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          verticalSpaceSemiLarge,
          // Header Section with Responsive Support Buttons
          if (isSmallScreen)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Back Button and Booking Info
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Booking #21938",
                          style: appTextTheme.titleMedium?.copyWith(
                            color: const Color(0xFF6A1B9A),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Booked",
                          style: appTextTheme.bodyMedium?.copyWith(
                            color: const Color(0xff6A6A6A),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Support Buttons in Wrap for Small Screens
                const Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    SupportButton(icon: SvgPaths.whatsapp, text: "Whatsapp us"),
                    SupportButton(icon: SvgPaths.call, text: "1800 3000 5149"),
                    SupportButton(icon: SvgPaths.chat_bubble,text: "24 x 7 Chat Support"),
                  ],
                ),
              ],
            )
          else
            // Desktop Layout for Header
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Booking #21938",
                          style: appTextTheme.titleMedium?.copyWith(
                            color: const Color(0xFF6A1B9A),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Booked",
                          style: appTextTheme.bodyMedium?.copyWith(
                            color: const Color(0xff6A6A6A),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const Spacer(),
                const Wrap(
                  spacing: 8,
                  children: [
                    SupportButton(icon: SvgPaths.whatsapp, text: "Whatsapp us"),
                    SupportButton(icon: SvgPaths.call, text: "1800 3000 5149"),
                    SupportButton(icon: SvgPaths.chat_bubble,text: "24 x 7 Chat Support"),
                  ],
                ),
              ],
            ),
          verticalSpaceMedium,

          // Main Content with Responsive Layout
          if (isSmallScreen)
            SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.only(left: 30),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildLeftSection(),
                    const SizedBox(height: 24),
                    _buildRightSection(),
                  ],
                ),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.only(left: 30),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 2,
                    child: SingleChildScrollView(child: _buildLeftSection()),
                  ),
                  const SizedBox(width: 50),
                  Expanded(
                    flex: 3,
                    child: SingleChildScrollView(child: _buildRightSection()),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildLeftSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildTaskDetailsCard(),
        const SizedBox(height: 24),
        const ClubCard(),
      ],
    );
  }

  Widget _buildRightSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BookedForSection(
          bookingDetails: BookingModel(
              id: 1,
              name: "Abhishek Chaturvedi",
              phone: "9381973928",
              scheduleSlot: DateTime.now(),
              address: AddressModel(
                id: 1,
                addressName: "Home",
                houseFlatFloorNo: "Shop No B101",
                buildingName: "Samartha Aishwarya",
                area: "Andheri West",
              ),
              note:
                  "Forem ipsum dolor sit amet, consectetur adipiscing elit. Nunc vulputate libero et velit interdum, ac aliquet odio mattis. Class aptent taciti sociosqu ad litora torquent per conubia nostra, per inceptos himenaeos.",
              pricingBreakdown: BreakDownPrice()),
        ),
        const SizedBox(height: 24),
        BmtAssuranceSection(
          isComeFromBookingDetailConfirmation: true,
          bookingDetails: widget.bookingDetails,
        ),
      ],
    );
  }

  Widget _buildTaskDetailsCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xffF2F2F2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Task details", style: appTextTheme.titleMedium),
              Text(
                "Booking ID #24554",
                style: appTextTheme.headlineSmall?.copyWith(
                  color: const Color(0xff6A6A6A),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildServiceItem(
                  icon: SvgPaths.plumbing,
                  title: 'Electrician',
                  subtitle: 'Inspection visit\n30 minutes',
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildServiceItem(
                  icon: SvgPaths.skillet,
                  title: 'Carpenty',
                  subtitle: 'Inspection visit\n30 minutes',
                ),
              ),
              Text(
                "₹ 500",
                style:
                    appTextTheme.bodySmall?.copyWith(color: Color(0xff6A6A6A)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          InkWell(
            onTap: () {},
            child: Row(
              children: [
                Text(
                  "Edit Add-ons",
                  style: appTextTheme.titleSmall,
                ),
                const SizedBox(
                  width: 4,
                ),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 15,
                  color: AppColors.primary,
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceItem(
      {required String icon, required String title, required String subtitle}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SvgPicture.asset(
          icon,
          width: 24,
          height: 24,
          color: const Color(0xffFF9800),
        ),
        const SizedBox(height: 8),
        Text(
          title,
          style: appTextTheme.titleSmall?.copyWith(color: Colors.black),
        ),
        Text(
          subtitle,
          style: appTextTheme.bodySmall?.copyWith(color: Color(0xff6A6A6A)),
        ),
      ],
    );
  }
}

class BookedForSection extends StatelessWidget {
  const BookedForSection(
      {super.key,
      required this.bookingDetails,
      this.isComeFromBookingDetailConfirmation = false});
  final BookingModel bookingDetails;
  final bool isComeFromBookingDetailConfirmation;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
          color: const Color(0xffF2F2F2).withOpacity(0.50),
          borderRadius: BorderRadius.circular(10)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Booked for", style: appTextTheme.titleMedium),
          verticalSpaceMediumLarge,
          _buildInfoRow(
            icon: const Icon(
              Icons.person_outline_outlined,
              color: Color(0xffCACACA),
            ),
            title: "Contact details",
            content: "${bookingDetails.name} | ${bookingDetails.phone}",
          ),
          verticalSpaceRegular,
          const CommonDivider(),
          verticalSpaceRegular,
          _buildInfoRow(
            icon: SvgPicture.asset(SvgPaths.locationOnn2,
                color: AppColors.thirdColor),
            title: "Address",
            content:
                "${bookingDetails.address?.addressName} | ${bookingDetails.address?.houseFlatFloorNo}, ${bookingDetails.address?.buildingName}, ${bookingDetails.address?.area}, ${bookingDetails.address?.houseFlatFloorNo},",
          ),
          verticalSpaceRegular,
          const CommonDivider(),
          verticalSpaceRegular,
          _buildInfoRow(
            icon: SvgPicture.asset(SvgPaths.calenderClock,
                color: AppColors.thirdColor),
            title: "Task scheduled for",
            content: AppUtils.formatScheduleDateTime(
                bookingDetails.scheduleSlot ?? DateTime.now()),
            action: isComeFromBookingDetailConfirmation
                ? null
                : InkWell(
                    onTap: () {},
                    child: Row(
                      children: [
                        Text(
                          "Reschedule task",
                          style: appTextTheme.titleSmall,
                        ),
                        const SizedBox(
                          width: 4,
                        ),
                        const Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 15,
                          color: AppColors.primary,
                        )
                      ],
                    ),
                  ),
          ),
          verticalSpaceRegular,
          const CommonDivider(),
          verticalSpaceRegular,
          _buildInfoRow(
              icon: SvgPicture.asset(
                SvgPaths.editIcon,
                color: const Color(0xffCACACA),
              ),
              title: "Note for the task man",
              content: bookingDetails.note ?? ""),
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required Widget icon,
    required String title,
    required String content,
    Widget? action,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
          ),
          child: icon,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    title,
                    style:
                        appTextTheme.titleSmall?.copyWith(color: Colors.black),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                content,
                style:
                    appTextTheme.bodySmall?.copyWith(color: Color(0xff6A6A6A)),
              ),
              if (action != null) const SizedBox(height: 8),
              if (action != null) action,
            ],
          ),
        ),
      ],
    );
  }
}

class CommonDivider extends StatelessWidget {
  const CommonDivider({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return const Divider(thickness: 2, color: AppColors.lightGreyColor);
  }
}

class BmtAssuranceSection extends StatelessWidget {
  const BmtAssuranceSection(
      {super.key,
      this.isComeFromBookingDetailConfirmation = false,this.bookingDetails});
  final bool isComeFromBookingDetailConfirmation;
  final BookingModel? bookingDetails;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(32),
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
        BmtAssuranceWidget(
          data: bookingDetails,
          isWeb: true,
          isComeFromBookingDetailConfirmation:
              isComeFromBookingDetailConfirmation,
        ),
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
          style: appTextTheme.headlineSmall?.copyWith(color: Color(0xff6A6A6A)),
        ),
        const SizedBox(
          height: 24,
        ),
        Text(
          "Learn more",
          style: appTextTheme.headlineSmall?.copyWith(
              color: const Color(0xff6A6A6A),
              decoration: TextDecoration.underline),
        ),
        const SizedBox(
          height: 24,
        ),
        if (isComeFromBookingDetailConfirmation == false)
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 16),
              side: const BorderSide(color: Colors.red),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () {},
            child: Text(
              'Cancel',
              style: appTextTheme.bodySmall?.copyWith(
                color: Colors.red,
                fontWeight: FontWeight.w400,
              ),
            ),
          )
        else
          Align(
            alignment: Alignment.bottomRight,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () {
                // context.router.push(BottomNavBarRoute(currentIndex: 0));
              },
              child: Text(
                "Explore more tasks",
                style: appTextTheme.bodyMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ),
        verticalSpaceLarge,
      ],
    );
  }

  Widget _buildAssuranceItem(String icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SvgPicture.asset(
          icon,
          width: 16,
          height: 16,
          color: const Color(0xffFF9800),
        ),
        horizontalSpaceSmall,
        Expanded(
          child: Text(
            text,
            style: appTextTheme.titleSmall?.copyWith(
              color: const Color(0xff6A6A6A),
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
      ],
    );
  }
}

class SupportButton extends StatelessWidget {
  const SupportButton({super.key, required this.icon, required this.text});
  final String icon;
  final String text;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xffF2F2F2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(
              icon,
              width: 20,
              height: 20,
            ),
            const SizedBox(width: 8),
            Text(
              text,
              style: appTextTheme.bodyMedium?.copyWith(
                fontSize: 14,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
