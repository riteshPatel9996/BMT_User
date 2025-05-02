import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/utility/app_utiles.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/profile/screens/sub_screens/your_booking_and_plan/plan_details.dart';
import 'package:bookmytask/feature/task/providers/fetch_booking_confirmed.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/theme/text_theme.dart';
import '../../../../../core/widgets/symmetric_padding.dart';
import '../../../widgets/booking_card.dart';
import '../../../widgets/wallet_card.dart';
import '../../../widgets/plan_card.dart';

class YourBookingPlane extends StatefulWidget {
  const YourBookingPlane({super.key});

  @override
  State<YourBookingPlane> createState() => _YourBookingPlaneState();
}

class _YourBookingPlaneState extends State<YourBookingPlane> with SingleTickerProviderStateMixin {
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
    return Scaffold(
      body: SafeArea(
        child: SymmetricPadding(
          vertical: 24,
          horizontal:16,
          child: Column(
            children: [
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: const Icon(Icons.arrow_back_ios_new_rounded,size: 16,color: AppColors.secondary,),
                      ),
                      horizontalSpaceTiny,
                      Text(
                        "Your bookings & plans",
                        style: appTextTheme.titleSmall,
                      ),
                    ],
                  ),
                  verticalSpaceMedium,
              Row(
                children: [
                  Expanded(
                    child: WalletCard(
                        startColor: const Color(0xff61007D),
                        endColor: const Color(0xffB000E3),
                        subtitle: "Savings ₹1,200",
                        action: "Explore benefits",
                        icon: Icons.chevron_right,
                        isTrue: true,
                        isPrice: false,
                        isTitle: false),
                  ),
                  horizontalSpaceSmall,
                  Expanded(
                    child: WalletCard(
                        startColor: const Color(0xffFFBB00),
                        endColor: const Color(0xffFF9800),
                        title: "Your wallet balance",
                        subtitle: "₹0",
                        action: "Add money",
                        icon: Icons.chevron_right,
                        isTrue: false,
                        isPrice: false,
                        isTitle: false),
                  ),
                ],
              ),
              verticalSpaceMedium,
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F5F5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal:16 ,vertical: 8),
                  child: TabBar(
                    controller: _tabController,
                    tabs: const [
                      Tab(text: 'Bookings'),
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
                    labelStyle: appTextTheme.labelMedium,
                    unselectedLabelStyle: appTextTheme.labelMedium
                  ),
                ),
              ),
              verticalSpaceMedium,
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: const [
                    BookingsList(),
                    PlansList(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class BookingsList extends ConsumerStatefulWidget {
  const BookingsList({super.key});

  @override
  ConsumerState<BookingsList> createState() => _BookingsListState();
}

class _BookingsListState extends ConsumerState<BookingsList> {
  @override
  Widget build(BuildContext context) {
    final bookings = ref.watch(fetchAllBookingProvider);
    return  bookings.when(data: (data){
     return ListView.builder(
        physics: const BouncingScrollPhysics(),
        scrollDirection: Axis.vertical,
        itemCount: data.length,
        itemBuilder: (context, index) {
          final booking = data[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: BookingCard(
              bookingId: booking.id ?? 0,
              scheduleSlot: AppUtils.formatDateTime(booking.scheduleSlot!),
              status: 'Booked',
              price: booking.pricingBreakdown.toPay.toString(),
              services: [
                ServiceInfo(
                  icon: Icons.electrical_services,
                  title: 'Electrician',
                  serviceName: booking.service?.name ?? ""
                ),
              ],
              onBookingDetails: () {},
              onBookAgain: () {},
            ),
          );
        },
      );
    },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) {
          return Center(
            child: Text('Error: ${error.toString()}'),
          );},);



    //   ListView(
    //   padding: EdgeInsets.zero,
    //   children: [
    //     BookingCard(
    //       status: 'Booked',
    //       price: '3234',
    //       services: [
    //         ServiceInfo(
    //           icon: Icons.electrical_services,
    //           title: 'Electrician',
    //         ),
    //         ServiceInfo(
    //           icon: Icons.handyman,
    //           title: 'Carpenty',
    //         ),
    //       ],
    //       onBookingDetails: () {},
    //       onBookAgain: () {},
    //     ),
    //     verticalSpaceRegular,
    //     BookingCard(
    //       status: 'Cancelled',
    //       services: [
    //         ServiceInfo(
    //           icon: Icons.electrical_services_rounded,
    //           title: 'Electrician',
    //         ),
    //         ServiceInfo(
    //           icon: Icons.handyman_rounded,
    //           title: 'Carpenty',
    //         ),
    //       ],
    //       onBookingDetails: () {},
    //       onBookAgain: () {},
    //     ),
    //   ],
    // );
  }
}

class PlansList extends StatelessWidget {
  const PlansList({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        PlanCard(
          length: 8,
          deliverLength: 2,
          planType: 'Quarterly maintenance package',
          services: 'Electrical / Plumbing / Gardening / Carpentry',
          onPlanDetails: () {
            Navigator.push(context, MaterialPageRoute(builder: (context)=> const PlanDetails()));
          },
          onAction: () {},
        ),
        verticalSpaceRegular,
        PlanCard(
          length: 24,
          deliverLength: 8,
          planType: 'Annual maintenance package',
          services: 'Electrical / Plumbing / Gardening / Carpentry',
          onPlanDetails: () {},
          onAction: () {},
        ),
        verticalSpaceRegular,
        PlanCard(
          length: 9,
          deliverLength: 3,
          planType: 'BookMyTask Club',
          services: '',
          onPlanDetails: () {
          },
          onAction: () {},
          isBookNow: true,
        ),
        verticalSpaceRegular,
        PlanCard(
          length: 5,
          deliverLength: 3,
          planType: 'Annual maintenance package',
          services: 'Electrical / Plumbing / Gardening / Carpentry',
          onPlanDetails: () {},
          onAction: () {},
          isExpired: true,
        ),
      ],
    );
  }
}
