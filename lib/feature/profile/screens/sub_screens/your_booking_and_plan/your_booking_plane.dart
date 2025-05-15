import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/utility/app_utiles.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/profile/provider/get_user_package_bookings_provider.dart';
import 'package:bookmytask/feature/profile/screens/sub_screens/your_booking_and_plan/plan_details.dart';
import 'package:bookmytask/feature/task/providers/fetch_booking_confirmed.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../../core/router/app_router.gr.dart';
import '../../../../../core/theme/text_theme.dart';
import '../../../../../core/widgets/symmetric_padding.dart';
import '../../../widgets/booking_card.dart';
import '../../../widgets/wallet_card.dart';
import '../../../widgets/plan_card.dart';
import '../../../widgets/rating_modal_sheet.dart';

@RoutePage()
class YourBookingPlanePage extends StatefulWidget {
  const YourBookingPlanePage({super.key});

  @override
  State<YourBookingPlanePage> createState() => _YourBookingPlaneState();
}

class _YourBookingPlaneState extends State<YourBookingPlanePage>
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
    return Scaffold(
      body: SafeArea(
        child: SymmetricPadding(
          vertical: 24,
          horizontal: 16,
          child: Column(
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 16,
                      color: AppColors.secondary,
                    ),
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
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
                      unselectedLabelStyle: appTextTheme.labelMedium),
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
    return bookings.when(
      data: (data) {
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
                      serviceName: booking.service?.name ?? ""),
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
        );
      },
    );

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

class PlansList extends ConsumerWidget {
  const PlansList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userPackageBookings = ref.watch(getUserPackageBookingsProvider);

    return userPackageBookings.when(
      data: (data) {
        if (data.isEmpty) {
          return const Center(child: Text('No plans found'));
        }

        return ListView.builder(
          padding: EdgeInsets.zero,
          itemCount: data.length,
          itemBuilder: (context, index) {
            final booking = data[index];
            final package = booking.package;
            final pricingBreakdown = booking.pricingBreakdown;

            // Extract package amount
            num packageAmount = 0;
            if (pricingBreakdown != null &&
                pricingBreakdown.items != null &&
                pricingBreakdown.items!.isNotEmpty) {
              final packageItem = pricingBreakdown.items!.firstWhere(
                (item) => item.type == 'package',
                orElse: () => pricingBreakdown.items!.first,
              );
              packageAmount = packageItem.amount ?? 0;
            }

            // Format created_at date
            String formattedDate = '';
            if (booking.createdAt != null) {
              formattedDate = DateFormat('dd MMM').format(booking.createdAt!);
            }
            final services = package?.categoryNames?.join(' / ') ?? '';
            final discountTotal = pricingBreakdown?.discountTotal ?? 0;

            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: CustomPlanCard(
                length: booking.primaryTotal ?? 0,
                deliverLength: booking.primaryUsed ?? 0,
                planType: package?.name ?? 'Package',
                services: services,
                id: booking.id ?? 0,
                date: formattedDate,
                price: packageAmount,
                discountTotal: discountTotal,
                onPlanDetails: () {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) =>  PlanDetailsPage(
                            userPackage: booking,
                          )));
                  // context.router.push(const PlanDetailsRoute());
                },
                onAction: () {},
                isExpired: false,
              ),
            );
          },
        );
      },
      error: (er, st) => Center(child: Text(er.toString())),
      loading: () => const Center(child: CircularProgressIndicator()),
    );
  }
}

class CustomPlanCard extends PlanCard {
  final int id;
  final String date;
  final num price;
  final num discountTotal;

  const CustomPlanCard({
    super.key,
    required super.planType,
    required super.services,
    required super.onPlanDetails,
    required super.onAction,
    required super.length,
    required super.deliverLength,
    required this.id,
    required this.date,
    required this.price,
    required this.discountTotal,
    super.isExpired = false,
  }) : super(isBookNow: false);

  @override
  State<PlanCard> createState() => _CustomPlanCardState();
}

class _CustomPlanCardState extends State<CustomPlanCard> {
  int _currentRating = 0;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Booking #${widget.id}',
                style: appTextTheme.bodyMedium?.copyWith(
                  color: AppColors.primary,
                ),
              ),
              Text(
                widget.date,
                style: appTextTheme.labelMedium?.copyWith(
                  color: const Color(0xFF6A6A6A),
                ),
              ),
            ],
          ),
          verticalSpaceSmall,
          Text(
            '₹${widget.price}',
            style: appTextTheme.headlineSmall
                ?.copyWith(color: const Color(0XFF6A6A6A)),
          ),
          verticalSpaceSmall,
          const Divider(height: 0, color: Color(0xffCACACA)),
          verticalSpaceSmall,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.planType,
                style: appTextTheme.bodyMedium?.copyWith(
                  color: AppColors.primary,
                ),
              ),
              verticalSpaceSmall,
              Text(
                widget.services,
                style: appTextTheme.headlineSmall?.copyWith(
                  color: const Color(0xFF6A6A6A),
                ),
              ),
              verticalSpaceRegular,
              // Progress indicator line
              widget.isExpired
                  ? Text(
                      "You saved ₹${widget.discountTotal} with this package!",
                      style: appTextTheme.bodyMedium
                          ?.copyWith(color: AppColors.primary),
                    )
                  : Row(
                      children: List.generate(
                        widget.length,
                        (index) => Flexible(
                          child: Container(
                            height: 4,
                            margin: EdgeInsets.only(
                                right: index == widget.length - 1 ? 0 : 4),
                            decoration: BoxDecoration(
                              color: index < widget.deliverLength
                                  ? AppColors.primary
                                  : const Color(0xFFDFC9E4),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                      ),
                    ),
              verticalSpaceRegular,
              widget.isExpired
                  ? Text(
                      "Expired on 22 Jun 2024",
                      style: appTextTheme.displaySmall
                          ?.copyWith(color: const Color(0xffD70015)),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            "You've used ${widget.deliverLength} hours of service",
                            style: appTextTheme.displaySmall?.copyWith(
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        Flexible(
                          child: Text(
                            "Valid until 04 Jan 2024",
                            style: appTextTheme.displaySmall?.copyWith(
                              color: const Color(0xFF6A6A6A),
                            ),
                          ),
                        ),
                      ],
                    ),
            ],
          ),
          verticalSpaceRegular,
          const Divider(height: 0, color: Color(0xffCACACA)),
          verticalSpaceRegular,
          InkWell(
            onTap: () {
              RatingModalSheet.show(context);
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Rate your experience',
                  style: appTextTheme.titleSmall
                      ?.copyWith(color: AppColors.primary),
                ),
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
                          index < _currentRating
                              ? Icons.star
                              : Icons.star_border,
                          size: 20,
                          color: AppColors.primary),
                    ),
                  ),
                ),
              ],
            ),
          ),
          verticalSpaceRegular,
          const Divider(height: 0, color: Color(0xffCACACA)),
          verticalSpaceRegular,
          Row(
            children: [
              OutlinedButton(
                onPressed: widget.onPlanDetails,
                style: ElevatedButton.styleFrom(
                  side: const BorderSide(color: AppColors.primary),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.symmetric(
                      vertical: 16.0, horizontal: 16),
                ),
                child: Text(
                  'Plan details',
                  style: appTextTheme.headlineSmall
                      ?.copyWith(color: AppColors.primary),
                ),
              ),
              horizontalSpaceRegular,
              widget.isExpired
                  ? OutlinedButton(
                      onPressed: widget.onPlanDetails,
                      style: ElevatedButton.styleFrom(
                        side: const BorderSide(color: Colors.red),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(
                            vertical: 16.0, horizontal: 16),
                      ),
                      child: Text(
                        "Renew now",
                        style: appTextTheme.headlineSmall?.copyWith(
                          color: Colors.red,
                        ),
                      ),
                    )
                  : Container(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.primary, AppColors.primary],
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          elevation: 0,
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          padding: const EdgeInsets.symmetric(
                              vertical: 16.0, horizontal: 16),
                        ),
                        onPressed: widget.onAction,
                        child: Text(
                          'Book again',
                          style: appTextTheme.headlineSmall?.copyWith(
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
            ],
          ),
        ],
      ),
    );
  }
}
