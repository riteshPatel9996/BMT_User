import 'package:bookmytask/feature/profile/screens/web_profile_card/booking_details_web.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/dialogs/rating_dialog.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/widgets/booking_card_web.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/widgets/wallet_widget.dart';
import 'package:bookmytask/feature/profile/widgets/contact_details_widget.dart';
import 'package:flutter/material.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:flutter_svg/svg.dart';
import '../../../../core/constants/paths.dart';
import '../../widgets/booking_card.dart';
import '../sub_screens/your_booking_and_plan/plan_details.dart';
import '../sub_screens/your_booking_and_plan/your_booking_plane.dart';

class YourBookingAndPlansCardWeb extends StatefulWidget {
  const YourBookingAndPlansCardWeb({required this.maxWidth, super.key});
  final double maxWidth;

  @override
  State<YourBookingAndPlansCardWeb> createState() =>
      _YourBookingAndPlansCardWebState();
}

class _YourBookingAndPlansCardWebState extends State<YourBookingAndPlansCardWeb>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        WalletScreenWidgets(maxWidth: widget.maxWidth),
        verticalSpaceRegular,
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F5F5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: TabBar(
                    controller: _tabController,
                    tabs: const [
                      Tab(
                        text: 'Bookings',
                      ),
                      Tab(text: 'Plans'),
                    ],
                    labelColor: AppColors.primary,
                    unselectedLabelColor: const Color(0xFF6A6A6A),
                    indicator: BoxDecoration(
                      color: const Color(0xFFDFC9E4),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    indicatorSize: TabBarIndicatorSize.tab,
                    dividerColor: Colors.transparent,
                    labelStyle: appTextTheme.displaySmall?.copyWith(
                      fontSize: 18,
                    ),
                    unselectedLabelStyle: appTextTheme.displaySmall?.copyWith(
                      fontSize: 18,
                    ),
                  ),
                ),
              ),
              verticalSpaceRegular,
              SizedBox(
                width: double.infinity,
                height: MediaQuery.of(context).size.height * 0.8,
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildBookingsTab(),
                    _planTabs(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBookingsTab() {
    return ListView.builder(
      itemCount: 3,
      itemBuilder: (context, index) {
        return BookingCardWeb(
          status: 'Booked',
          price: "QMC",
          services: [
            ServiceInfo(
              icon: Icons.electrical_services,
              title: 'Electrician',
              serviceName: ""
            ),
            ServiceInfo(
              icon: Icons.handyman,
              title: 'Carpenty',
              serviceName: ""
            ),
          ],
          onBookingDetails: () {},
          onBookAgain: () {},
        );
      },
    );
  }

  Widget _planTabs() {
    return SingleChildScrollView(
      child: Column(
        children: [
          PlansBookingCardWeb(),
          verticalSpaceSmall,
          PlansBookingCardWeb(),
          verticalSpaceSmall,
          PlansBookingCardWeb(),
          verticalSpaceSmall,
          PlansBookingCardWeb(
            isClubCard: true,
          ),
          verticalSpaceSmall,
          PlansBookingCardWeb(),
          verticalSpaceLarge100
        ],
      ),
    );
  }
}
