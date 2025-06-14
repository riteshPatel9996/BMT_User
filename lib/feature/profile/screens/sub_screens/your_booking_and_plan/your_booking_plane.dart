import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/utility/app_utiles.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/profile/provider/get_user_package_bookings_provider.dart';
import 'package:bookmytask/feature/profile/screens/sub_screens/book_package_services.dart';
import 'package:bookmytask/feature/profile/screens/sub_screens/your_booking_and_plan/plan_details.dart';
import 'package:bookmytask/feature/task/providers/fetch_booking_confirmed.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/dialogs/rating_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../../core/theme/text_theme.dart';
import '../../../../../core/widgets/symmetric_padding.dart';
import '../../../../home/providers/categories_provider.dart';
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
  
  String _formatStatus(String status) {
    if (status == "pending_payment" || status == "payment_completed") {
      return "Booked";
    }
    if (status.isEmpty) return status;
    return status[0].toUpperCase() + status.substring(1).toLowerCase();
  }

  Future<void> _onRefresh() async {
    ref.invalidate(fetchAllServiceBookingProfileProvider);
    await ref.read(fetchAllServiceBookingProfileProvider(null).future);
  }

  @override
  Widget build(BuildContext context) {
    final bookings = ref.watch(fetchAllServiceBookingProfileProvider(null));
    return bookings.when(
      data: (data) {
        return RefreshIndicator(
          onRefresh: _onRefresh,
          color: AppColors.primary,
          backgroundColor: Colors.white,
          strokeWidth: 3.0,
          displacement: 40.0,
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            scrollDirection: Axis.vertical,
            itemCount: data.length,
            itemBuilder: (context, index) {
              final booking = data[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: BookingCard(
                  bookingId: booking.id ?? 0,
                  scheduleSlot: AppUtils.formatDateTime(booking.scheduleSlot!),
                  status: _formatStatus(booking.status ?? ""),
                  price: booking.pricingBreakdown.total.toString(),
                  rating:  booking.ratings,
                  services: [
                    ServiceInfo(
                      icon: Icons.electrical_services,
                      title: booking.category?.name ?? "",
                      serviceName:
                          booking.service?.name ?? "",
                      time: "${booking.service?.avgDurationBookingDetails.toString()} hours"
                    )
                  ],
                  onBookingDetails: () {
                    context.router.push(BookingDetailsRoute(bookingId:booking.id! ));
                  },
                  onBookAgain: () {},
                ),
              );
            },
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) {
        return Center(
          child: Text('Error: ${error.toString()}'),
        );
      },
    );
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

            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: CustomPlanCard(
                length: booking.primaryTotal ?? 0,
                deliverLength: booking.primaryUsed ?? 0,
                planType: package?.name ?? 'Package',
                services: package?.categoryNames?.join(' / ') ?? '',
                id: booking.id ?? 0,
                date: formattedDate,
                price: packageAmount,
                discountTotal: pricingBreakdown?.discountTotal ?? 0,
                secondaryLength: booking.secondaryTotal ?? 0,
                secondaryDeliverLength: booking.secondaryUsed ?? 0,
                primaryUnit: booking.primaryUnit ?? '',
                secondaryUnit: booking.secondaryUnit,
                onPlanDetails: () {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => PlanDetailsPage(
                                userPackage: booking,
                              )));
                  // context.router.push(const PlanDetailsRoute());
                },
                onAction: () {
                  final packageType = booking.package?.packageType;
                  if (packageType == 'LINKED_TO_SERVICE') {
                  } else if (packageType == 'DIRECT') {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (context) {
                        return PackageInfoSheet(
                          packageName: booking.package?.name ?? 'Package',
                          packageType: packageType!,
                        );
                      },
                    );
                  } else {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (context) {
                        return SelectCategorySheet(
                          categoriesId: booking.package!.categoryIds!,
                          packageBookingId: booking.id ?? 0,
                          packageId: booking.package?.id ?? 0,
                        );
                      },
                    );
                  }
                },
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
  final int secondaryLength;
  final int secondaryDeliverLength;
  final String primaryUnit;
  final String? secondaryUnit;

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
    required this.secondaryLength,
    required this.secondaryDeliverLength,
    required this.primaryUnit,
    required this.secondaryUnit,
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
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Primary progress indicator
                        Row(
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

                         Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                          "You've used ${widget.deliverLength} ${widget.primaryUnit}  of service",
                            style: appTextTheme.displaySmall?.copyWith(
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        if(widget.secondaryLength == 0 && widget.secondaryUnit== null)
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
                          verticalSpaceRegular,

                        // Secondary progress indicator (only if data exists)
                        if (widget.secondaryLength > 0 && widget.secondaryUnit != null) ...[
                          verticalSpaceTiny,
                          Row(
                            children: List.generate(
                              widget.secondaryLength,
                              (index) => Flexible(
                                child: Container(
                                  height: 4,
                                  margin: EdgeInsets.only(
                                      right: index == widget.secondaryLength - 1
                                          ? 0
                                          : 4),
                                  decoration: BoxDecoration(
                                    color: index < widget.secondaryDeliverLength
                                        ? AppColors.secondary
                                        : const Color(0xFFDFC9E4),
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        
                          
                        ],
                      ],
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
                        if(widget.secondaryLength > 0 && widget.secondaryUnit != null)...[
                        Flexible(
                          child: Text(
                          "You've used ${widget.secondaryDeliverLength} ${widget.secondaryUnit}  of service",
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
                      ],
                    ),
            ],
          ),
          verticalSpaceRegular,
          const Divider(height: 0, color: Color(0xffCACACA)),
          verticalSpaceRegular,
          InkWell(
            onTap: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (context) => RatingDialog(
                  bookingId: widget.id,
                ),
              );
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
                        color: AppColors.primary,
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

class SelectCategorySheet extends StatelessWidget {
  const SelectCategorySheet({
    required this.categoriesId,
    required this.packageBookingId,
    required this.packageId,
    super.key,
  });
  final List<int> categoriesId;
  final int packageBookingId;
  final int packageId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: DraggableScrollableSheet(
        initialChildSize: 0.5,
        minChildSize: 0.5,
        maxChildSize: 0.94,
        snap: true,
        snapSizes: const [0.5, 0.94],
        builder: (context, scrollController) {
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                top: -28,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 12),
                    width: 48,
                    height: 8,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                ),
              ),
              SelectCategoryDetails(
                categoriesId: categoriesId,
                scrollController: scrollController,
                packageBookingId: packageBookingId,
                packageId: packageId,
              ),
            ],
          );
        },
      ),
    );
  }
}

class SelectCategoryDetails extends ConsumerStatefulWidget {
  const SelectCategoryDetails(
      {required this.scrollController,
      required this.categoriesId,
      required this.packageBookingId,
      required this.packageId,
      super.key});
  final List<int> categoriesId;
  final ScrollController scrollController;
  final int packageBookingId;
  final int packageId;

  @override
  ConsumerState<SelectCategoryDetails> createState() =>
      _SelectCategoryDetailsState();
}

class _SelectCategoryDetailsState extends ConsumerState<SelectCategoryDetails> {
  final ValueNotifier<bool> _isLoadingNotifier = ValueNotifier<bool>(false);

  @override
  Widget build(BuildContext context) {
    final categories =
        ref.watch(getSelectedCategoriesProvider(widget.categoriesId));

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Choose a Category",
              style: appTextTheme.titleMedium,
            ),
            verticalSpaceMedium,
            Expanded(
              child: categories.when(
                data: (categoryList) {
                  if (categoryList.isEmpty) {
                    return Center(
                      child: Text(
                        'No categories available',
                        style: appTextTheme.labelMedium
                            ?.copyWith(color: AppColors.primary),
                      ),
                    );
                  }
                  return ListView.builder(
                    controller: widget.scrollController,
                    itemCount: categoryList.length,
                    itemBuilder: (context, index) {
                      final category = categoryList[index];

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child: GestureDetector(
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => BookPackageServices(
                                  packageBookingId: widget.packageBookingId,
                                  categoryId: category.id ?? 0,
                                  packageId: widget.packageId,
                                ),
                              ),
                            );
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              color: Colors.white,
                              border: Border.all(
                                width: 1,
                                color: const Color(0xffCACACA),
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 16.0,
                                horizontal: 16,
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  Icon(
                                    category.icon,
                                    color: AppColors.secondary,
                                    size: 24,
                                  ),
                                  horizontalSpaceSmall,
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          category.name ?? "Category",
                                          style: appTextTheme.titleSmall,
                                        ),
                                        if (category.description != null) ...[
                                          verticalSpaceSmall,
                                          Text(
                                            category.description!,
                                            style: appTextTheme.bodySmall
                                                ?.copyWith(
                                              color: AppColors.secondary,
                                            ),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  const Align(
                                    alignment: Alignment.centerRight,
                                    child: Icon(
                                      Icons.chevron_right,
                                      color: AppColors.secondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
                error: (error, stackTrace) => Center(
                  child: Text('Error: ${error.toString()}'),
                ),
                loading: () => const Center(
                  child: CircularProgressIndicator(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PackageInfoSheet extends StatelessWidget {
  const PackageInfoSheet({
    required this.packageName,
    required this.packageType,
    super.key,
  });

  final String packageName;
  final String packageType;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: DraggableScrollableSheet(
        initialChildSize: 0.4,
        minChildSize: 0.4,
        maxChildSize: 0.6,
        snap: true,
        snapSizes: const [0.4, 0.6],
        builder: (context, scrollController) {
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                top: -28,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 12),
                    width: 48,
                    height: 8,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                ),
              ),
              PackageInfoDetails(
                packageName: packageName,
                packageType: packageType,
                scrollController: scrollController,
              ),
            ],
          );
        },
      ),
    );
  }
}

class PackageInfoDetails extends StatelessWidget {
  const PackageInfoDetails({
    required this.packageName,
    required this.packageType,
    required this.scrollController,
    super.key,
  });

  final String packageName;
  final String packageType;
  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    String displayMessage;
    if (packageType == 'LINKED_TO_SERVICE') {
      displayMessage = 'Linked to Service Type Package';
    } else if (packageType == 'DIRECT') {
      displayMessage = 'Direct Type Package';
    } else {
      displayMessage = 'Package Information';
    }

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              packageName,
              style: appTextTheme.titleMedium,
            ),
            verticalSpaceMedium,
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: const Color(0xFFE0E0E0),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Icon(
                    packageType == 'LINKED_TO_SERVICE'
                        ? Icons.link_rounded
                        : Icons.inventory_2_outlined,
                    size: 48,
                    color: AppColors.primary,
                  ),
                  verticalSpaceMedium,
                  Text(
                    displayMessage,
                    style: appTextTheme.titleSmall?.copyWith(
                      color: AppColors.primary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  verticalSpaceSmall,
                  Text(
                    packageType == 'LINKED_TO_SERVICE'
                        ? 'This package is directly linked to a specific service and can be booked automatically.'
                        : 'This is a direct booking package with predefined configurations.',
                    style: appTextTheme.bodySmall?.copyWith(
                      color: const Color(0xFF6A6A6A),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(
                  'Got it',
                  style: appTextTheme.titleSmall?.copyWith(
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
