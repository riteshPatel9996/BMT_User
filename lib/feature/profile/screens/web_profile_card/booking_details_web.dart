import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/app_utiles.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/profile/provider/booking_otp_provider.dart';
import 'package:bookmytask/feature/profile/provider/fetch_wallet_balance_provider.dart';
import 'package:bookmytask/feature/profile/provider/get_user_service_bookings_provider.dart';
import 'package:bookmytask/feature/profile/provider/user_action_booking_provider.dart';
import 'package:bookmytask/feature/profile/screens/payment_summary/payment_summary_screen.dart';
import 'package:bookmytask/feature/profile/screens/sub_screens/your_booking_and_plan/booking_details.dart';
import 'package:bookmytask/feature/profile/widgets/contact_details_widget.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/widgets/profile_sub_header_widget.dart';
import 'package:bookmytask/feature/profile/widgets/booking_details_widgets/taskman_details_card.dart';
import 'package:bookmytask/core/utility/url_launcher_utility.dart';
import 'package:bookmytask/feature/service/web_widgets/billing_section_web_widget.dart';
import 'package:bookmytask/feature/task/models/service_price_breakdown.dart';
import 'package:bookmytask/feature/task/models/user_package.dart';
import 'package:bookmytask/feature/task/providers/booking_notifier.dart';
import 'package:bookmytask/feature/task/providers/fetch_booking_confirmed.dart';
import 'package:bookmytask/feature/task/widgets/cart_widget/service_policy_model_sheet.dart';
import 'package:bookmytask/feature/task/widgets/sub_widget/task_schedule_widget.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../home/widgets/top_nav_bar_web.dart';
import '../../../task/widgets/cancellation_policy_widget.dart';
import '../../../task/widgets/service_policy_widget.dart';
import '../../model/booking_detail_model.dart';
import '../../widgets/cancelation_widgets_sheet/cancelation_policy.dart';
import '../../widgets/cancelation_widgets_sheet/cancelation_sheet.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class BookingDetailsWeb extends ConsumerWidget {
  const BookingDetailsWeb({super.key, required this.bookingId});
  final int bookingId;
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
                      BookingDetailsBody(
                        maxWidth: constraints.maxWidth,
                        bookingId: bookingId,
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

class BookingDetailsBody extends ConsumerStatefulWidget {
  const BookingDetailsBody(
      {required this.maxWidth, required this.bookingId, super.key});
  final double maxWidth;
  final int bookingId;

  @override
  ConsumerState<BookingDetailsBody> createState() => _BookingDetailsBodyState();
}

class _BookingDetailsBodyState extends ConsumerState<BookingDetailsBody> {
  Future<void> _refreshBookingDetails() async {
    ref.invalidate(walletBalanceProvider);
    ref.invalidate(getServiceBookingDetailsProvider(widget.bookingId));
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
    final bookingConfirmDetails =
        ref.watch(getServiceBookingDetailsProvider(widget.bookingId));
    final startBooking = ref.watch(bookingStartOtpProvider(widget.bookingId));
    final endBooking = ref.watch(bookingEndOtpProvider(widget.bookingId));

    return RefreshIndicator(
      onRefresh: _refreshBookingDetails,
      color: AppColors.primary,
      child: SingleChildScrollView(
        child: Padding(
            padding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 121.0),
            child: bookingConfirmDetails.when(
                data: (bookingData) {
                  return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  verticalSpaceSemiLarge,
                  // Header Section with Responsive Support Buttons
                  if (isMobile) ...[
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Back Button and Booking Info
                        Row(
                          children: [
                            IconButton(
                              icon:
                                  const Icon(Icons.arrow_back_ios_new_rounded),
                              onPressed: () => Navigator.pop(context),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Booking #${bookingData.id}",
                                  style: appTextTheme.titleMedium?.copyWith(
                                    color: const Color(0xFF6A1B9A),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  AppUtils.formatStatus(
                                      bookingData.status ?? "Booked"),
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
                      ],
                    ),
                    verticalSpaceMedium,
                  ],

                  // Main Content with Responsive Layout
                  if (isMobile)
                    SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.only(left: 30),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildLeftSection(bookingData),
                            const SizedBox(height: 24),
                            _buildRightSection(bookingData),
                          ],
                        ),
                      ),
                    )
                  else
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
                              child: _buildLeftSection(bookingData)),
                        ),
                        const SizedBox(width: 50),
                        Expanded(
                          flex: 2,
                          child: SingleChildScrollView(
                              child: _buildRightSection(bookingData)),
                        ),
                      ],
                    ),
                ],
              );
            },
            error: (error, stack) => Text(error.toString()),
            loading: () => const Center(child: CircularProgressIndicator()),
          ),
        ),
      ),
    );
  }

  Widget _buildLeftSection(BookingDetailsModel bookingData) {
    // Watch for pending addon actions
    final pendingAddonActions =
        ref.watch(pendingAddonActionsProvider(widget.bookingId));
    final startBooking = ref.watch(bookingStartOtpProvider(widget.bookingId));
    final endBooking = ref.watch(bookingEndOtpProvider(widget.bookingId));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Booking #${bookingData.id}",
              style: appTextTheme.titleMedium?.copyWith(
                fontSize: kIsWeb ? 24 : 24.sp,
                color: const Color(0xFF6A1B9A),
              ),
            ),
            verticalSpaceSmall,
            Text(
              AppUtils.formatStatus(bookingData.status ?? "Booked"),
              style: appTextTheme.bodyMedium?.copyWith(
                color: const Color(0xff6A6A6A),
              ),
            ),
          ],
        ),
        verticalSpaceSemiLarge,
        _buildTaskDetailsCard(bookingData),
        pendingAddonActions.when(
          data: (actions) {
            if (actions.isNotEmpty) {
              return Column(
                children: [
                  verticalSpaceMedium,
                  AdditionalAddonsVerification(
                    actions: actions,
                    bookingId: widget.bookingId,
                  ),
                ],
              );
            }
            return const SizedBox.shrink();
          },
          loading: () => const SizedBox.shrink(),
          error: (error, stack) => const SizedBox.shrink(),
        ),
        verticalSpaceMedium,
        // OTP Container - show based on booking status
        if (!_isBookingCancelled(bookingData.status))
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 8.0,
                  offset: const Offset(0, 4),
                ),
              ],
              color: const Color(0xffFF9800),
            ),
            child: startBooking.when(
              data: (startOtp) {
                return endBooking.when(
                  data: (endOtp) {
                    String title = "OTP to start the service";
                    String otpValue = "Waiting...";
                    Color otpColor = AppColors.primary;

                    if (startOtp != null) {
                      if (startOtp.status != 'used') {
                        title = "OTP to start the service";
                        otpValue = startOtp.otp;
                      } else {
                        if (endOtp != null) {
                          if (endOtp.status != 'used') {
                            title = "OTP to end the service";
                            otpValue = endOtp.otp;
                          } else {
                            title = "Service completed";
                            otpValue = "✓ Done";
                            otpColor = Colors.green;
                          }
                        } else {
                          title = "Waiting for end OTP";
                          otpValue = "Pending...";
                        }
                      }
                    }

                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          title,
                          style: appTextTheme.labelMedium
                              ?.copyWith(color: Colors.white),
                        ),
                        Text(
                          otpValue.length == 6 &&
                                  otpValue != "✓ Done" &&
                                  otpValue != "Pending..." &&
                                  otpValue != "Waiting..."
                              ? '${otpValue.substring(0, 3)} ${otpValue.substring(3)}'
                              : otpValue,
                          style: appTextTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700, color: Colors.white),
                        ),
                      ],
                    );
                  },
                  error: (er, st) => Text(
                    er.toString(),
                    style: appTextTheme.bodySmall?.copyWith(color: Colors.red),
                  ),
                  loading: () => const SizedBox.shrink(),
                );
              },
              error: (er, st) => Text(
                er.toString(),
                style: appTextTheme.bodySmall?.copyWith(color: Colors.red),
              ),
              loading: () => const SizedBox.shrink(),
            ),
          ),
        verticalSpaceMedium,
        // Assigned Taskman Section
        TaskmanDetailsCard(
          taskmen: bookingData.taskman ?? [],
          isTaskCompleted: bookingData.status == "completed",
          bookingId: bookingData.id ?? 0,
        ),
        if (bookingData.taskman != null) verticalSpaceMedium,
        InkWell(
          onTap: () {
            Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => PaymentSummaryPage(
                    bookingId: widget.bookingId,
                  ),
                ));
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              color: const Color(0xffF2F2F2).withOpacity(.5),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "View Payment Summary",
                  style: appTextTheme.titleSmall
                      ?.copyWith(color: AppColors.primary),
                ),
                const Icon(
                  Icons.arrow_forward_ios,
                  color: AppColors.primary,
                  size: 16,
                ),
              ],
            ),
          ),
        ),
        verticalSpaceRegular,
        const ClubCard(),
      ],
    );
  }

  bool _isBookingCancelled(String? status) {
    return status?.toLowerCase() == 'cancelled';
  }

  Widget _buildRightSection(BookingDetailsModel bookingData) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Wrap(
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
        Column(
          children: [
            BookedForSection(bookingDetails: bookingData),
            const SizedBox(height: 24),
            Column(
              children: [
                BmtAssuranceSection(
                  isComeFromBookingDetailConfirmation: false,
                  bookingDetails: bookingData,
                ),
              ],
            ),
          ],
        )
      ],
    );
  }

  Widget _buildTaskDetailsCard(BookingDetailsModel bookingData) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: AppColors.lightGreyColor.withOpacity(0.5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Task details",
                style: appTextTheme.titleMedium?.copyWith(
                  fontSize: kIsWeb ? 24 : 24.sp,
                  color: const Color(0xFF6A1B9A),
                ),
              ),
              Text(
                "Booking ID #${bookingData.id}",
                style: appTextTheme.headlineSmall?.copyWith(
                  fontSize: kIsWeb ? 14 : 14.sp,
                  color: const Color(0xff6A6A6A),
                ),
              ),
            ],
          ),
          verticalSpaceMediumLarge,
          if (bookingData.services != null &&
              bookingData.services!.isNotEmpty) ...[
            ...bookingData.services!.asMap().entries.map((entry) {
              final index = entry.key;
              final service = entry.value;
              final isLast = index == bookingData.services!.length - 1;
              // final int lengthOfAddons= bookingData;

              return Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.electrical_services_rounded,
                        color: Color(0xffD9D9D9),
                        size: 32,
                      ),
                      horizontalSpaceSmall,
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  bookingData.categories?.isNotEmpty == true
                                      ? bookingData.categories![0].name ?? ''
                                      : '',
                                  style: appTextTheme.titleSmall?.copyWith(
                                      color: Colors.black, fontSize: kIsWeb ? 16 : 16.sp),
                                ),
                                Text(
                                  '₹${service.amountPaid ?? 0}',
                                  style: appTextTheme.bodySmall
                                      ?.copyWith(color: AppColors.secondary),
                                ),
                              ],
                            ),
                            verticalSpaceSmall,
                            Row(
                              children: [
                                Text(
                                  service.name ?? '',
                                  style: appTextTheme.headlineSmall?.copyWith(
                                    color: const Color(0xFF6A6A6A),
                                  ),
                                ),
                                horizontalSpaceSmall,
                                Text(
                                  ' | ',
                                  style: appTextTheme.headlineSmall?.copyWith(
                                    color: AppColors.thirdColor,
                                  ),
                                ),
                                horizontalSpaceSmall,
                                Text(
                                  AppUtils.formatDuration(service.avgDuration),
                                  style: appTextTheme.headlineSmall?.copyWith(
                                    color: const Color(0xFF6A6A6A),
                                  ),
                                ),
                              ],
                            ),
                            verticalSpaceSmall,
                            Column(
                              children: [
                                ...bookingData.addons?.map((addon) {
                                      if (addon.addons?.serviceId ==
                                          service.id) {
                                        return Column(
                                          children: [
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Text(
                                                  addon.addons?.name ?? '',
                                                  style: appTextTheme.bodySmall
                                                      ?.copyWith(
                                                    color: AppColors.secondary,
                                                  ),
                                                ),
                                                Text(
                                                  addon.amountPaid.toString() ==
                                                          "0"
                                                      ? "Free"
                                                      : "₹${addon.amountPaid.toString()}",
                                                  style: appTextTheme.bodySmall
                                                      ?.copyWith(
                                                    color: AppColors.secondary,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            verticalSpaceSmall,
                                          ],
                                        );
                                      }
                                      return const SizedBox.shrink();
                                    }) ??
                                    [],
                              ],
                            )
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (!isLast) ...[
                    verticalSpaceRegular,
                    const Divider(
                      height: 1,
                      thickness: 1,
                      color: Color(0xFFE0E0E0),
                    ),
                    verticalSpaceRegular,
                  ],
                ],
              );
            }).toList(),
          ] else ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.electrical_services_rounded,
                  color: Color(0xffD9D9D9),
                  size: 32,
                ),
                horizontalSpaceSmall,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Electrical Service',
                        style: appTextTheme.titleSmall
                            ?.copyWith(color: Colors.black, fontSize: kIsWeb ? 16 : 16.sp),
                      ),
                      verticalSpaceSmall,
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
                            '1 hour',
                            style: appTextTheme.headlineSmall?.copyWith(
                              color: const Color(0xFF6A6A6A),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class BookedForSection extends ConsumerStatefulWidget {
  const BookedForSection(
      {super.key,
      required this.bookingDetails,
      this.isComeFromBookingDetailConfirmation = false});
  final BookingDetailsModel bookingDetails;
  final bool isComeFromBookingDetailConfirmation;

  @override
  ConsumerState<BookedForSection> createState() => _BookedForSectionState();
}

class _BookedForSectionState extends ConsumerState<BookedForSection> {
  bool _isBookingCancelled(String? status) {
    return status?.toLowerCase() == 'cancelled';
  }

  bool _isBookingCompleted(String? status) {
    return status?.toLowerCase() == 'completed';
  }

  Future<void> handleRescheduleTask() async {
    final currentScheduleTime = widget.bookingDetails.scheduleSlot != null
        ? DateTime.parse(widget.bookingDetails.scheduleSlot!).toLocal()
        : null;

    if (currentScheduleTime == null) {
      Fluttertoast.showToast(
        msg: 'Schedule time not available',
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
      return;
    }

    // Check if the current schedule time is less than 3 hours away
    final now = DateTime.now();
    final difference = currentScheduleTime.difference(now);

    if (difference.inHours < 3) {
      // Show error message if less than 3 hours remaining
      Fluttertoast.showToast(
        msg:
            'You cannot reschedule a task less than 3 hours before the service start time.',
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
      return;
    }

    ref.read(bookingProvider.notifier).updateTaskSchedule(currentScheduleTime);

    // Get service IDs from booking details
    final serviceIds = widget.bookingDetails.services
        ?.map((service) => service.id)
        .whereType<int>()
        .toList() ?? [];

    if (serviceIds.isEmpty) {
      Fluttertoast.showToast(
        msg: 'No services found for rescheduling',
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
      return;
    }

    await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => TaskScheduleModelSheet(
        isRescheduling: true,
        bookingId: widget.bookingDetails.id,
        currentScheduleTime: currentScheduleTime,
        serviceIds: serviceIds,
      ),
    );
    ref.read(bookingProvider.notifier).reset();
  }

  @override
  Widget build(BuildContext context) {
    final isDesktopView = ResponsiveBreakpoints.of(context).largerThan(TABLET);
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
          color: const Color(0xffF2F2F2).withOpacity(0.50),
          borderRadius: BorderRadius.circular(10)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Booked for",
              style: appTextTheme.titleMedium?.copyWith(fontSize: kIsWeb ? 32 : 32.sp)),
          verticalSpaceMediumLarge,
          _buildInfoRow(
            icon: SvgPicture.asset(SvgPaths.person,
                height: 24, width: 24, color: AppColors.thirdColor),
            title: "Contact details",
            content: Text(
              "${widget.bookingDetails.name ?? 'N/A'}  |  ${AppUtils.formatPhoneNumber(widget.bookingDetails.phone)}",
              style: appTextTheme.bodySmall
                  ?.copyWith(fontSize: kIsWeb ? 16 : 16.sp, color: Color(0xff6A6A6A)),
            ),
          ),
          verticalSpaceRegular,
          const CommonDivider(),
          verticalSpaceRegular,
          _buildInfoRow(
            icon: SvgPicture.asset(SvgPaths.locationOnn2,
                height: 24, width: 24, color: AppColors.thirdColor),
            title: "Address",
            content: Text(
              "${widget.bookingDetails.address?.name ?? 'N/A'}  |  ${widget.bookingDetails.address?.houseFlatFloor ?? ''}, ${widget.bookingDetails.address?.buildingName ?? ''}, ${widget.bookingDetails.address?.area ?? ''}, ${widget.bookingDetails.address?.pincode ?? ''}",
              style: appTextTheme.bodySmall
                  ?.copyWith(fontSize: kIsWeb ? 16 : 16.sp, color: Color(0xff6A6A6A)),
            ),
          ),
          verticalSpaceRegular,
          const CommonDivider(),
          verticalSpaceRegular,
          widget.isComeFromBookingDetailConfirmation == false
              ? _buildInfoRow(
                  icon: SvgPicture.asset(SvgPaths.calenderClock,
                      height: 24, width: 24, color: AppColors.thirdColor),
                  title: "Task scheduled for",
                  content: Text(
                    AppUtils.formatScheduleDateTime(widget
                                .bookingDetails.scheduleSlot !=
                            null
                        ? DateTime.parse(widget.bookingDetails.scheduleSlot!)
                            .toLocal()
                        : DateTime.now()),
                    style: appTextTheme.bodySmall
                        ?.copyWith(fontSize: kIsWeb ? 16 : 16.sp, color: Color(0xff6A6A6A)),
                  ),
                  editOntap: ((!_isBookingCancelled(
                              widget.bookingDetails.status) &&
                          !_isBookingCompleted(widget.bookingDetails.status)) &&
                      widget.isComeFromBookingDetailConfirmation == false),
                  addNote: false,
                  onTap: ((_isBookingCancelled(widget.bookingDetails.status) &&
                              _isBookingCompleted(
                                  widget.bookingDetails.status)) ||
                          widget.isComeFromBookingDetailConfirmation)
                      ? null
                      : () async {
                          await handleRescheduleTask();
                        })
              : _buildInfoRow(
                  icon: SvgPicture.asset(SvgPaths.locationOnn2,
                      height: 24, width: 24, color: AppColors.thirdColor),
                  title: "Address",
                  content: Text(
                    "${widget.bookingDetails.address?.name ?? 'N/A'}  |  ${widget.bookingDetails.address?.houseFlatFloor ?? ''}, ${widget.bookingDetails.address?.buildingName ?? ''}, ${widget.bookingDetails.address?.area ?? ''}, ${widget.bookingDetails.address?.pincode ?? ''}",
                    style: appTextTheme.bodySmall
                        ?.copyWith(fontSize: kIsWeb ? 16 : 16.sp, color: Color(0xff6A6A6A)),
                  ),
                ),
          verticalSpaceRegular,
          const CommonDivider(),
          verticalSpaceRegular,
          _buildInfoRow(
              icon: SvgPicture.asset(
                SvgPaths.editIcon,
                height: 20,
                width: 20,
                color: const Color(0xffCACACA),
              ),
              title: "Note for the task man",
              content: widget.bookingDetails.note != null &&
                      widget.bookingDetails.note!.isNotEmpty
                  ? Text(
                      widget.bookingDetails.note!,
                      style: appTextTheme.bodySmall
                          ?.copyWith(fontSize: kIsWeb ? 16 : 16.sp, color: Color(0xff6A6A6A)),
                    )
                  : const SizedBox.shrink(),
              editOntap: ((!_isBookingCancelled(widget.bookingDetails.status) &&
                      !_isBookingCompleted(widget.bookingDetails.status)) &&
                  widget.isComeFromBookingDetailConfirmation == false),
              addNote: true,
              onTap: _isBookingCancelled(widget.bookingDetails.status) &&
                      _isBookingCompleted(widget.bookingDetails.status)
                  ? null
                  : () {
                      final hasNote = widget.bookingDetails.note != null &&
                          widget.bookingDetails.note!.isNotEmpty;
                      final isMobileView =
                          ResponsiveBreakpoints.of(context).smallerThan(TABLET);
                      if (isDesktopView == false || !isMobileView) {
                        showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          builder: (context) => BookingNoteModelSheet(
                            isUpdate: hasNote,
                            currentNote: widget.bookingDetails.note,
                            bookingId: widget.bookingDetails.id!,
                            onNoteUpdated: () {
                              ref.invalidate(getServiceBookingDetailsProvider(
                                  widget.bookingDetails.id!));
                            },
                          ),
                        );
                      } else {
                        showDialog(
                          context: context,
                          barrierDismissible: true,
                          builder: (context) => BookingNoteModelSheet(
                            isUpdate: hasNote,
                            currentNote: widget.bookingDetails.note,
                            bookingId: widget.bookingDetails.id!,
                            onNoteUpdated: () {
                              // Refresh the booking data after note update
                              ref.invalidate(bookingConfirmedProvider(
                                  widget.bookingDetails.id!));
                            },
                          ),
                        );
                      }
                    })
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required Widget icon,
    required String title,
    required Widget content,
    Widget? action,
    bool? editOntap,
    bool addNote = false,
    void Function()? onTap,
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
              content is String
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          content as String,
                          style: appTextTheme.bodySmall?.copyWith(
                              fontSize: kIsWeb ? 16 : 16.sp, color: Color(0xff6A6A6A)),
                        ),
                      ],
                    )
                  : Column(
                      children: [
                        verticalSpaceTiny,
                        content,
                      ],
                    ),
              if (editOntap == true) ...[
                verticalSpaceSmall,
                InkWell(
                  onTap: onTap,
                  child: Row(
                    children: [
                      Text(
                        addNote
                            ? (content is String && (content as String) == "N/A"
                                ? "Add note"
                                : "Edit note")
                            : "Reschedule task",
                        style: appTextTheme.titleSmall?.copyWith(
                          color: AppColors.primary,
                          fontSize: kIsWeb ? 14 : 14.sp,
                        ),
                      ),
                      horizontalSpaceTiny,
                      const Icon(
                        Icons.arrow_forward_ios_rounded,
                        color: AppColors.primary,
                        size: 13,
                      ),
                    ],
                  ),
                ),
              ],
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
      this.isComeFromBookingDetailConfirmation = false,
      this.bookingDetails,
      this.userPackage});
  final bool isComeFromBookingDetailConfirmation;
  final BookingDetailsModel? bookingDetails;
  final UserPackage? userPackage;

  bool _isScheduleTimePassed() {
    if (bookingDetails?.scheduleSlot == null) return false;
    try {
      final scheduleTime = DateTime.parse(bookingDetails!.scheduleSlot!).toLocal();
      final now = DateTime.now();
      return now.isAfter(scheduleTime);
    } catch (e) {
      return false;
    }
  }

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
              color: Color(0xff6A6A6A), fontSize: kIsWeb ? 12 : 12.sp,
            ),
          ),
        ),
        const SizedBox(
          height: 24,
        ),
        // Payment Details Card - using same component as cart and mobile
        BillingDetails(
          priceBreakdown: userPackage != null
              ? (userPackage?.pricingBreakdown ?? BreakDownPrice())
              : (bookingDetails?.pricingBreakdown ?? BreakDownPrice()),
          title: "Payment details",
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
        GestureDetector(
          onTap: () {
            showDialog(
              context: context,
              builder: (context) => ServicePolicyModelSheet(
                width: MediaQuery.of(context).size.width * 0.7,
                height: MediaQuery.of(context).size.height * 0.55,
                title: "Our cancellation policy",
              ),
            );
          },
          child: Text(
            "Learn more",
            style: appTextTheme.headlineSmall?.copyWith(
                color: const Color(0xff6A6A6A),
                decoration: TextDecoration.underline),
          ),
        ),
        const SizedBox(
          height: 24,
        ),
        if (isComeFromBookingDetailConfirmation == false &&
            bookingDetails != null &&
            bookingDetails!.status?.toLowerCase() != 'cancelled' &&
            !_isScheduleTimePassed())
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 16),
              side: const BorderSide(color: Colors.red),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () {
              CancellationBottomSheet(
                context: context,
                bookingId: bookingDetails!.id,
                onReschedule: () async {
                  // Handle reschedule if needed
                },
              ).show();
            },
            child: Text(
              'Cancel booking',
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
                context.router.replace(const HomeRoute());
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
  const SupportButton(
      {super.key,
      required this.icon,
      required this.text,
      this.bookingDetailsWeb = false});
  final String icon;
  final String text;
  final bool? bookingDetailsWeb;
  
  void _handleTap(BuildContext context) {
    // Determine action based on icon path
    if (icon == SvgPaths.whatsapp || icon == SvgPaths.chat_bubble) {
      // WhatsApp or Chat - launch WhatsApp
      UrlLauncherUtility.launchBookMyTaskWhatsApp(context);
    } else if (icon == SvgPaths.call) {
      // Call - launch phone dialer
      const phoneNumber = '+91180030005149';
      UrlLauncherUtility.launchBookMyTaskPhoneCall(context, phoneNumber);
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _handleTap(context),
      child: Container(
        constraints: const BoxConstraints(minWidth: 120),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        decoration: BoxDecoration(
          color: const Color(0xffF2F2F2),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(
              icon,
              width: bookingDetailsWeb == true ? 24 : 20,
              height: bookingDetailsWeb == true ? 24 : 20,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                text,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: appTextTheme.bodyMedium?.copyWith(
                  fontSize: kIsWeb ? 14 : 14.sp,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
