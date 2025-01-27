import 'package:bookmytask/feature/profile/screens/web_profile_card/booking_details_web.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/dialogs/rating_dialog.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/widgets/wallet_widget.dart';
import 'package:flutter/material.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:flutter_svg/svg.dart';
import '../../../../core/constants/paths.dart';
import '../../widgets/booking_card.dart';

class YourBookingAndPlansCard extends StatefulWidget {
  const YourBookingAndPlansCard({required this.maxWidth, super.key});
  final double maxWidth;

  @override
  State<YourBookingAndPlansCard> createState() =>
      _YourBookingAndPlansCardState();
}

class _YourBookingAndPlansCardState extends State<YourBookingAndPlansCard>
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
                    _buildPlansTab(),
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
            ),
            ServiceInfo(
              icon: Icons.handyman,
              title: 'Carpenty',
            ),
          ],
          onBookingDetails: () {},
          onBookAgain: () {},
        );
      },
    );
  }

  Widget _buildPlansTab() {
    return ListView.builder(
      itemCount: 2, // Example plans
      itemBuilder: (context, index) {
        return _buildPlanCard();
      },
    );
  }

  Widget _buildPlanCard() {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: Color(0xFFE6E6E6)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'BMT Club Membership',
              style: appTextTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            verticalSpaceSmall,
            Text(
              'Valid till 23 Jun 2024',
              style: appTextTheme.bodyMedium?.copyWith(
                color: AppColors.greyColor2,
              ),
            ),
            verticalSpaceRegular,
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: () {},
                  style: TextButton.styleFrom(
                    side: const BorderSide(color: AppColors.primary),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    'View details',
                    style: appTextTheme.bodyMedium?.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    'Renew plan',
                    style: appTextTheme.bodyMedium?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class BookingCardWeb extends StatefulWidget {
  final String status;
  final String? price;
  final List<ServiceInfo> services;
  final VoidCallback onBookingDetails;
  final VoidCallback onBookAgain;

  const BookingCardWeb({
    super.key,
    required this.status,
    this.price,
    required this.services,
    required this.onBookingDetails,
    required this.onBookAgain,
  });

  @override
  State<BookingCardWeb> createState() => _BookingCardState();
}

class _BookingCardState extends State<BookingCardWeb> {
  int _currentRating = 0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isSmallScreen = constraints.maxWidth < 600;
        return Container(
          padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE0E0E0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isSmallScreen) 
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'Booking #21938',
                      style: appTextTheme.bodyMedium?.copyWith(color: AppColors.primary),
                    ),
                    Text(
                      "Bandra, Mumbai | 23 Jun",
                      style: appTextTheme.labelMedium?.copyWith(
                        color: const Color(0xFF6A6A6A),
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SvgPicture.asset(
                          widget.status == 'Cancelled' ? SvgPaths.incomplete : SvgPaths.logo,
                          color: widget.status == 'Cancelled'
                              ? const Color(0xff6A6A6A)
                              : Colors.orange,
                          height: 16,
                          width: 16,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          widget.status,
                          style: appTextTheme.labelMedium?.copyWith(
                            color: const Color(0xFF6A6A6A),
                          ),
                        ),
                        if (widget.price != null) ...[
                          const SizedBox(width: 4),
                          Text(
                            '| ${widget.price}',
                            style: appTextTheme.bodySmall?.copyWith(color: const Color(0xff6A6A6A)),
                          ),
                        ],
                      ],
                    ),
                  ],
                )
              else
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Text(
                      'Booking #21938',
                      style: appTextTheme.bodyMedium?.copyWith(color: AppColors.primary),
                    ),
                    horizontalSpaceSmall,
                    Text(
                      "Bandra, Mumbai | 23 Jun",
                      style: appTextTheme.labelMedium?.copyWith(
                        color: const Color(0xFF6A6A6A),
                      ),
                    ),
                    const Spacer(),
                    SvgPicture.asset(
                      widget.status == 'Cancelled' ? SvgPaths.incomplete : SvgPaths.logo,
                      color: widget.status == 'Cancelled'
                          ? const Color(0xff6A6A6A)
                          : Colors.orange,
                      height: 16,
                      width: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      widget.status,
                      style: appTextTheme.labelMedium?.copyWith(
                        color: const Color(0xFF6A6A6A),
                      ),
                    ),
                    if (widget.price != null) ...[
                      const SizedBox(width: 4),
                      Text(
                        '| ${widget.price}',
                        style: appTextTheme.bodySmall?.copyWith(color: const Color(0xff6A6A6A)),
                      ),
                    ],
                  ],
                ),
              verticalSpaceRegular,
              const Divider(color: Color(0xffCACACA)),
              verticalSpaceRegular,
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: widget.services
                      .map((service) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ServiceCard(
                              icon: service.icon,
                              title: service.title,
                            ),
                          ))
                      .toList(),
                ),
              ),
              verticalSpaceRegular,
              const Divider(color: Color(0xffCACACA)),
              verticalSpaceRegular,
              if (isSmallScreen)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InkWell(
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (context) => const RatingDialog(
                          ),
                        );
                      },
                      child: Row(
                        children: [
                          Text(
                            'Rate your experience',
                            style: appTextTheme.titleSmall,
                          ),
                          horizontalSpaceSmall,
                          Row(
                            children: List.generate(
                              5,
                              (index) => InkWell(
                                onTap: () {
                                  setState(() {
                                    _currentRating = index + 1;
                                  });
                                },
                                child: Icon(
                                  index < _currentRating ? Icons.star : Icons.star_border,
                                  size: 20,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    verticalSpaceRegular,
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {},
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: AppColors.primary),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                            ),
                            child: Text(
                              'Booking details',
                              style: appTextTheme.labelMedium?.copyWith(color: AppColors.primary),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: widget.onBookAgain,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xff61007D),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                            ),
                            child: Text(
                              'Book again',
                              style: appTextTheme.labelMedium?.copyWith(color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                )
              else
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    InkWell(
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (context) => const RatingDialog(
                          ),
                        );
                      },
                      child: Row(
                        children: [
                          Text(
                            'Rate your experience',
                            style: appTextTheme.titleSmall,
                          ),
                          horizontalSpaceSmall,
                          Row(
                            children: List.generate(
                              5,
                              (index) => InkWell(
                                onTap: () {
                                  setState(() {
                                    _currentRating = index + 1;
                                  });
                                },
                                child: Icon(
                                  index < _currentRating ? Icons.star : Icons.star_border,
                                  size: 20,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        OutlinedButton(
                          onPressed: () {
                            Navigator.push(context, MaterialPageRoute(builder: (context)=>BookingDetailsWeb()));
                          },
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppColors.primary),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                          ),
                          child: Text(
                            'Booking details',
                            style: appTextTheme.labelMedium?.copyWith(color: AppColors.primary),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: widget.onBookAgain,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xff61007D),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                          ),
                          child: Text(
                            'Book again',
                            style: appTextTheme.labelMedium?.copyWith(color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }
}

