import 'package:bookmytask/feature/profile/screens/web_profile_card/widgets/booking_card_web.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/widgets/wallet_widget.dart';
import 'package:flutter/material.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../widgets/booking_card.dart';

class YourBookingAndPlansCardWeb extends StatefulWidget {
  const YourBookingAndPlansCardWeb({ super.key});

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
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        isMobile  || isTablet ? verticalSpaceRegular : const SizedBox.shrink(),
        const WalletScreenWidgets(),
        verticalSpaceSemiLarge,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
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
                    fontSize:isMobile ? 14:isTablet ? 16 :18,
                  ),
                  unselectedLabelStyle: appTextTheme.displaySmall?.copyWith(
                    fontSize:isMobile ? 14:isTablet ? 16 :18,
                  ),
                ),
              ),
            ),
            verticalSpaceSemiLarge,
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
          verticalSpaceRegular,
          PlansBookingCardWeb(),
          verticalSpaceMediumLarge,
          PlansBookingCardWeb(),
          verticalSpaceMediumLarge,
          PlansBookingCardWeb(),
          verticalSpaceMediumLarge,
          PlansBookingCardWeb(
            isClubCard: true,
          ),
          verticalSpaceMediumLarge,
          PlansBookingCardWeb(),
          verticalSpaceLarge100
        ],
      ),
    );
  }
}
