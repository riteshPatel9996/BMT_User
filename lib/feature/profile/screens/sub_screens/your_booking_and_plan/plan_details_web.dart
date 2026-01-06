import 'package:auto_route/annotations.dart';
import 'package:bookmytask/core/utility/app_utiles.dart';
import 'package:bookmytask/feature/profile/widgets/sub_widgets/progress_bar_indicator.dart';
import 'package:bookmytask/feature/task/providers/fetch_booking_confirmed.dart';
import 'package:bookmytask/feature/profile/shimmer/plan_detail_shimmer.dart';
import 'package:bookmytask/feature/profile/service/profile_task_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../../../core/constants/paths.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/text_theme.dart';
import '../../../../../core/utility/design_utility.dart';
import '../../../../home/widgets/top_nav_bar_web.dart';
import '../../../../task/models/user_package.dart';
import '../../../widgets/booking_card.dart';
import '../../../widgets/contact_details_widget.dart';
import '../../web_profile_card/booking_details_web.dart';
import '../../web_profile_card/widgets/profile_sub_header_widget.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

@RoutePage()
class PlanDetailsWebPage extends ConsumerWidget {
  const PlanDetailsWebPage({super.key, required this.userPackage});
  final UserPackage userPackage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
                      verticalSpaceSemiLarge,
                      PlanDetailsBodyPage(
                          userPackage:userPackage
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

@RoutePage()
class PlanDetailsBodyPage extends ConsumerStatefulWidget {
  const PlanDetailsBodyPage({
    super.key,
    required this.userPackage,
  });
  final UserPackage userPackage;

  @override
  ConsumerState<PlanDetailsBodyPage> createState() => _PlanDetailsBodyPageState();
}

class _PlanDetailsBodyPageState extends ConsumerState<PlanDetailsBodyPage> {
  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<bool> _isLoadingNotifier = ValueNotifier<bool>(false);

  Future<void> _refreshBookings() async {
    ref.invalidate(fetchAllServiceBookingProfileProvider(widget.userPackage.id));
  }

  Future<void> _handleRenewPackage() async {
    await ref.read(profileTaskServiceProvider).handleRenewPackage(
      userPackage: widget.userPackage,
      context: context,
      isLoadingNotifier: _isLoadingNotifier,
    );
  }

  Future<void> _handleBookNow() async {
    await ref.read(profileTaskServiceProvider).handleBookNow(
      userPackage: widget.userPackage,
      context: context,
      isLoadingNotifier: _isLoadingNotifier,
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _isLoadingNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
    final userPackage = widget.userPackage;
    final bookingService =
        ref.watch(fetchAllServiceBookingProfileProvider(widget.userPackage.id));
    // Responsive breakpoints

    final expiryDate = userPackage.expiryAt;
    final isExpired = expiryDate != null && expiryDate.isBefore(DateTime.now());
    final isCompleted = (userPackage.primaryTotal == userPackage.primaryUsed) ||
        (userPackage.secondaryTotal != null &&
            userPackage.secondaryUsed != null &&
            userPackage.secondaryTotal == userPackage.secondaryUsed);

    return RefreshIndicator(
      onRefresh: _refreshBookings,
      color: AppColors.primary,
      child: SingleChildScrollView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: isMobile || isTablet ? 16 : 121.0,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Main Content with Responsive Layout
            if (isMobile || isTablet)
            // Mobile Layout - Single Column
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildLeftSection(userPackage, isMobile || isTablet),
                  const SizedBox(height: 24),
                  _buildRightSection(bookingService),
                ],
              )
            else
            // Desktop Layout - Two Columns
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 24,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Expanded(
                    flex: 2,
                    child: SingleChildScrollView(
                      child: _buildLeftSection(
                          userPackage, isMobile || isTablet),
                    ),
                  ),
                  const SizedBox(width: 50),
                  Expanded(
                    flex: 2,
                    child: SingleChildScrollView(
                      child: _buildRightSection(bookingService),
                    ),
                  ),
                ],
              ),
            // Add bottom button for all screen sizes (matching mobile)
            verticalSpaceMedium,
            _buildActionButton(userPackage, isExpired, isCompleted),
          ],
        ),
      ),
    ),
    );
  }

  Widget _buildLeftSection(UserPackage userPackage, bool isSmallScreen) {
    final expiryDate = userPackage.expiryAt;
    final isExpired = expiryDate != null && expiryDate.isBefore(DateTime.now());
    final isCompleted = (userPackage.primaryTotal == userPackage.primaryUsed) ||
        (userPackage.secondaryTotal != null &&
            userPackage.secondaryUsed != null &&
            userPackage.secondaryTotal == userPackage.secondaryUsed);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              userPackage.package?.name ?? "Quarterly maintenance package",
              style: appTextTheme.titleMedium?.copyWith(
                  fontSize: kIsWeb ? 24 : 24.sp,
                  color: AppColors.primary),
            ),
            verticalSpaceSmall,
            Text(
              userPackage.package?.servingCategories?.map((cat) => cat.name).where((name) => name != null).join(' / ') ?? '',
              style: appTextTheme.titleSmall
                  ?.copyWith(
                  fontSize: kIsWeb ? 18 : 18.sp,
                  color: const Color(0xff6A6A6A)),
            ),
          ],
        ),
        verticalSpaceSemiLarge,
        // Progress Container with status-based styling
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          decoration: BoxDecoration(
            color:
                isExpired ? const Color(0xffFF9800) : const Color(0XFFF2F2F2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Booking #${userPackage.id}",style: appTextTheme.bodyMedium?.copyWith(
                    color: AppColors.primary
                  ),),
                  Text("₹ ${userPackage.pricingBreakdown?.toPay}",style: appTextTheme.bodyMedium?.copyWith(
                      color: AppColors.secondary
                  ),),
                ],
              ),
              verticalSpaceRegular,
              const Divider(height: 0,color: Color(0xffCACACA),),
              verticalSpaceRegular,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (isExpired) ...[
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Expired on ${AppUtils.simpleFormatDateWithYear(expiryDate)}",
                          style: appTextTheme.headlineSmall
                              ?.copyWith(color: Colors.red),
                        ),
                        verticalSpaceRegular,
                        Text("You saved ₹xxxx with this package!",
                            style: appTextTheme.bodyMedium
                                ?.copyWith(color: Colors.white)),
                      ],
                    ),
                  ] else ...[
                    Text(
                      isCompleted
                          ? "Completed on ${AppUtils.simpleFormatDateWithYear(expiryDate)}"
                          : "Valid until ${AppUtils.simpleFormatDateWithYear(expiryDate)}",
                      style: appTextTheme.displaySmall?.copyWith(
                        fontSize: kIsWeb ? 16 : 16.sp,
                          color: isCompleted
                              ? Colors.green
                              : const Color(0xff6A6A6A)),
                    ),
                  ],
                ],
              ),
              if (!isExpired) ...[
                verticalSpaceSmall,
                ProgressIndicatorBar(
                  isDesktop: true,
                  isFromPackageDetail: true,
                  primaryTotal: userPackage.primaryTotal ?? 0,
                  primaryUsed: userPackage.primaryUsed ?? 0,
                  primaryUnit: userPackage.primaryUnit ?? "",
                  secondaryTotal: userPackage.secondaryTotal,
                  secondaryUnit: userPackage.secondaryUnit,
                  secondaryUsed: userPackage.secondaryUsed,
                  date: userPackage.expiryAt ?? DateTime.now(),
                ),
              ],
            ],
          ),
        ),
        verticalSpaceMedium,
        const ClubCard(),
        verticalSpaceLarge,
        if (!isSmallScreen)
          _buildActionButton(userPackage, isExpired, isCompleted),
      ],
    );
  }

  Widget _buildActionButton(UserPackage userPackage, bool isExpired, bool isCompleted) {
    if (isExpired || isCompleted) {
      return ValueListenableBuilder<bool>(
        valueListenable: _isLoadingNotifier,
        builder: (context, isLoading, _) {
          return AppUtils.ContainerActionButton(
            context: context,
            text: "Renew now to continue saving",
            isLoading: isLoading,
            onPressed: _handleRenewPackage,
          );
        },
      );
    } else {
      return ValueListenableBuilder<bool>(
        valueListenable: _isLoadingNotifier,
        builder: (context, isLoading, _) {
          return AppUtils.ContainerActionButton(
            context: context,
            text: (userPackage.primaryUsed ?? 0) == 0 ? "Book now" : "Book again",
            isLoading: isLoading,
            onPressed: _handleBookNow,
          );
        },
      );
    }
  }

  bool _shouldShowRenewButton() {
    final userPackage = widget.userPackage;
    final expiryDate = userPackage.expiryAt;
    final isExpired = expiryDate != null && expiryDate.isBefore(DateTime.now());
    final isCompleted = (userPackage.primaryTotal == userPackage.primaryUsed) ||
        (userPackage.secondaryTotal != null &&
            userPackage.secondaryUsed != null &&
            userPackage.secondaryTotal == userPackage.secondaryUsed);

    return isExpired || isCompleted;
  }

  Widget _buildRightSection(AsyncValue bookingService) {
    final userPackage = widget.userPackage;
    final expiryDate = userPackage.expiryAt;
    final isExpired = expiryDate != null && expiryDate.isBefore(DateTime.now());
    final isCompleted = (userPackage.primaryTotal == userPackage.primaryUsed) ||
        (userPackage.secondaryTotal != null &&
            userPackage.secondaryUsed != null &&
            userPackage.secondaryTotal == userPackage.secondaryUsed);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 16,
          children: [
            SupportButton(
                bookingDetailsWeb: true,
                icon: SvgPaths.whatsapp,
                text: "Whatsapp us"),
            SupportButton(
                bookingDetailsWeb: true,
                icon: SvgPaths.call,
                text: "1800 3000 5149"),
            SupportButton(
                bookingDetailsWeb: true,
                icon: SvgPaths.chat_bubble,
                text: "24 x 7 Chat Support"),
          ],
        ),
        verticalSpaceSemiLarge,
        Text(
          "Bookings made",
          style: appTextTheme.titleMedium?.copyWith(
            color: AppColors.primary,
            fontSize: kIsWeb ? 24 : 24.sp
          ),
        ),
        verticalSpaceMedium,
        bookingService.when(
          data: (data) {
            if (data.isEmpty) {
              return Center(
                child: Text(
                  'No booked services found.',
                  style: appTextTheme.labelMedium
                      ?.copyWith(color: AppColors.primary),
                ),
              );
            }
            return ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              scrollDirection: Axis.vertical,
              itemCount: data.length,
              itemBuilder: (context, index) {
                final booking = data[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: BookingCard(
                    booking: booking,
                    isPlanExpiredOrCompleted: isExpired || isCompleted,
                  ),
                );
              },
            );
          },
          error: (er, st) => Center(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                'Error loading service bookings: ${er.toString()}',
                style: appTextTheme.labelMedium?.copyWith(color: Colors.red),
              ),
            ),
          ),
          loading: () => const PlanDetailShimmer(),
        ),
      ],
    );
  }
}

//        if (isSmallScreen && _shouldShowRenewButton())
//           ValueListenableBuilder<bool>(
//             valueListenable: _isLoadingNotifier,
//             builder: (context, isLoading, _) {
//               return AppUtils.ContainerActionButton(
//                 context: context,
//                 text: "Renew now to continue saving",
//                 isLoading: isLoading,
//                 onPressed: _handleRenewPackage,
//               );
//             },
//           ),