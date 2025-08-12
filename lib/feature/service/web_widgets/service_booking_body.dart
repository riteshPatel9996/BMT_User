import 'package:bookmytask/core/utility/app_utiles.dart';
import 'package:bookmytask/core/widgets/common_model_sheet.dart';
import 'package:bookmytask/feature/task/models/booking_data.dart';
import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:bookmytask/feature/task/providers/booking_notifier.dart';
import 'package:bookmytask/feature/task/screens/Booking_confirmed_screen.dart';
import 'package:bookmytask/feature/task/service/task_service.dart';
import 'package:bookmytask/feature/task/widgets/add_note_modelsheet_widget.dart';
import 'package:bookmytask/feature/task/widgets/cancellation_policy_widget.dart';
import 'package:bookmytask/feature/task/widgets/club_card_task.dart';
import 'package:bookmytask/feature/task/widgets/service_agrement.dart';
import 'package:bookmytask/feature/task/widgets/sub_widget/saved_address_task_widget.dart';
import 'package:bookmytask/feature/task/widgets/sub_widget/task_schedule_widget.dart';
import 'package:bookmytask/feature/task/widgets/sub_widget/user_details_task_widget.dart';
import 'package:bookmytask/feature/user/model/address_model.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../core/constants/paths.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utility/design_utility.dart';
import '../../../core/widgets/dotted_line_painter_widget.dart';
import '../../home/widgets/task_card.dart';
import '../../task/screens/cart_screen.dart';
import 'billing_section_web_widget.dart';

class ServiceBookingBody extends ConsumerStatefulWidget {
  const ServiceBookingBody(
      {super.key,
      required this.service,
      required this.categoryId,
      required this.isFromPackage,
      this.optionId,
      this.packageId,
      required this.canEditAddons,
      this.packageBookingId,
      required this.isPackageServiceBooking});
  final ServiceModel service;
  final int categoryId;
  final int? optionId;
  final bool isFromPackage;
  final int? packageId;
  final bool canEditAddons;
  final int? packageBookingId;
  final bool isPackageServiceBooking;

  @override
  ConsumerState<ServiceBookingBody> createState() => _ServiceBookingBodyState();
}

class _ServiceBookingBodyState extends ConsumerState<ServiceBookingBody> {
  bool agreeToProvide = true;
  bool pledgeDignity = true;

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile
            ? 16
            : isTablet
                ? 32
                : 121,
      ),
      child: Column(
        children: [
          isTablet
              ? _buildMobileLayout()
              : _buildDesktopLayout(
                  isMobile,
                  widget.service,
                  widget.categoryId,
                  widget.optionId,
                  widget.isFromPackage,
                  widget.packageId,
                  widget.canEditAddons,
                  widget.isPackageServiceBooking),
          verticalSpaceLarge,
        ],
      ),
    );
  }

  Widget _buildMobileLayout() {
    return const Column(
      children: [],
    );
  }

  Widget _buildDesktopLayout(
      bool isMobile,
      ServiceModel service,
      int categoryId,
      int? optionId,
      bool isFromPackage,
      int? packageId,
      bool canEditAddons,
      bool isPackageServiceBooking) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isFromPackage == false) verticalStepTracker(),
        horizontalSpaceRegular,
        Expanded(
            child: DetailsForBooking(
          categoryId,
          service,
          optionId,
          isFromPackage,
          packageId,
          widget.packageBookingId,
          isPackageServiceBooking,
        )),
        horizontalSpaceMedium,
        Expanded(child: serviceBookingInfo(isMobile, service, canEditAddons)),
      ],
    );
  }

  Widget verticalStepTracker() {
    final bookingData = ref.watch(bookingProvider);

    List<bool> steps = [true, true, bookingData.taskSchedule != null, false];

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32.0),
      child: Column(
        children: List.generate(steps.length, (index) {
          bool isActive = steps[index];
          bool isLast = index == steps.length - 1;

          Color lineColor = const Color(0xff6A6A6A);
          if (!isLast) {
            lineColor =
                steps[index + 1] ? const Color(0xffFF9800) : Colors.grey;
          }

          return Column(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: isActive
                      ? const Color(0xffFF9800)
                      : const Color(0xffEBEBEB),
                  shape: BoxShape.circle,
                ),
                child: Padding(
                  padding: const EdgeInsets.only(
                      left: 7, top: 8, bottom: 8, right: 5),
                  child: SvgPicture.asset(
                    SvgPaths.logo,
                    color: Colors.white,
                    height: 20,
                    width: 20,
                  ),
                ),
              ),
              if (!isLast)
                SizedBox(
                  height: 64,
                  child: CustomPaint(
                    painter: DottedLinePainter(color: lineColor),
                  ),
                ),
            ],
          );
        }),
      ),
    );
  }

  Widget serviceBookingInfo(
      bool isMobile, ServiceModel service, bool canEditAddons) {
    final bookingData = ref.watch(bookingProvider);
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            color: const Color(0XFFF2F2F2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: [
              // TaskDetailsListtile(
              //   canEditAddons: canEditAddons,
              //   service: service,
              //   categoryId: 2,
              // ),
              const Padding(
                padding: EdgeInsets.all(16),
                child: ClubCardTask(),
              ),
            ],
          ),
        ),
        verticalSpaceMedium,
        InkWell(
          onTap: () {
            showDialog(
                context: context,
                builder: (dialogContext) => Builder(builder: (builderContext) {
                      return CommonWebModalSheet(
                          child: IntrinsicHeight(
                        child: SizedBox(
                            width:
                                MediaQuery.of(builderContext).size.width * 0.35,
                            child: const AddNoteModelSheet()),
                      ));
                    }));
          },
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xffF2F2F2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 11, vertical: 11),
                    decoration: const BoxDecoration(
                      color: Color(0xffD9D9D9),
                      shape: BoxShape.circle,
                    ),
                    child: SvgPicture.asset(
                      SvgPaths.editIcon,
                      width: 18,
                      height: 18,
                      color: AppColors.secondary,
                    )),
                horizontalSpaceSmall,
                Text(
                  bookingData.notes != null && bookingData.notes!.isNotEmpty
                      ? bookingData.notes!
                      : "Add a note for the Service Executive",
                  style: appTextTheme.titleSmall
                      ?.copyWith(fontSize: 18, color: AppColors.secondary),
                ),
              ],
            ),
          ),
        ),
        verticalSpaceMedium,
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0XFFF2F2F2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Tasks often booked together",
                style: appTextTheme.bodyMedium
                    ?.copyWith(fontSize: 24, color: AppColors.primary),
              ),
              verticalSpaceMedium,
              SizedBox(
                height: 220,
                child: ListView.builder(
                  physics: const BouncingScrollPhysics(),
                  scrollDirection: Axis.horizontal,
                  itemCount: 10,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: EdgeInsets.only(right: isMobile ? 16.0 : 8),
                      child: SizedBox(
                        width: 160,
                        child: TaskCard(
                          isMobile: isMobile ? true : false,
                          addIcon: true,
                          isDiscounted: false,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        verticalSpaceMedium,
        // Container(
        //   padding: const EdgeInsets.all(16),
        //   decoration: BoxDecoration(
        //     color: const Color(0xffF2F2F2),
        //     borderRadius: BorderRadius.circular(8),
        //   ),
        //   child: Row(
        //     mainAxisAlignment: MainAxisAlignment.start,
        //     children: [
        //       Container(
        //         padding: const EdgeInsets.all(10),
        //         decoration: const BoxDecoration(
        //           color: Color(0xffE5E5E5),
        //           shape: BoxShape.circle,
        //         ),
        //         child: const Icon(
        //           Icons.percent,
        //           size: 21,
        //           color: AppColors.secondary,
        //         ),
        //       ),
        //       horizontalSpaceSmall,
        //       Text(
        //         "Apply coupons & offers",
        //         style: appTextTheme.titleSmall
        //             ?.copyWith(fontSize: 18, color: AppColors.secondary),
        //       ),
        //       const Spacer(),
        //       Text(
        //         "1 offer",
        //         style: appTextTheme.titleSmall,
        //       ),
        //       const Icon(
        //         Icons.keyboard_arrow_right,
        //         color: AppColors.primary,
        //       ),
        //     ],
        //   ),
        // ),
        verticalSpaceMedium,
        (widget.isPackageServiceBooking &&
                (bookingData.priceBreakdown?.toPay == null ||
                    (bookingData.priceBreakdown?.toPay ?? 0) <= 0))
            ? const SizedBox()
            : const BillingSectionWeb(),
      ],
    );
  }
}

class TaskInfoCard extends StatelessWidget {
  const TaskInfoCard(
      {super.key,
      required this.icon,
      this.title,
      this.subTitle,
      this.description,
      required this.onTap,
      this.widget,
      this.isPay = false});
  final IconData icon;
  final String? title;
  final String? subTitle;
  final String? description;
  final void Function()? onTap;
  final Widget? widget;
  final bool isPay;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0XFFF2F2F2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Color(0xffE5E5E5),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 32,
              color: AppColors.secondary,
            ),
          ),
          horizontalSpaceSmall,
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                isPay
                    ? Flexible(child: (widget ?? const SizedBox()))
                    : Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (title != null)
                              Text(
                                title ?? '',
                                style: appTextTheme.titleSmall,
                                overflow: TextOverflow.ellipsis,
                              ),
                            if (subTitle != null) ...[
                              verticalSpaceSmall,
                              Text(
                                subTitle ?? '',
                                style: appTextTheme.bodyMedium
                                    ?.copyWith(color: Colors.black),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 2,
                              ),
                            ],
                            if (description != null)
                              Text(
                                description ?? '',
                                style: appTextTheme.headlineSmall
                                    ?.copyWith(color: AppColors.secondary),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 3,
                              ),
                          ],
                        ),
                      ),
                isPay
                    ? const SizedBox.shrink()
                    : InkWell(
                        onTap: onTap,
                        child: SvgPicture.asset(
                          SvgPaths.editIcon,
                          height: 18,
                          width: 18,
                        ))
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class DetailsForBooking extends ConsumerStatefulWidget {
  const DetailsForBooking(
      this.categoryId,
      this.service,
      this.optionId,
      this.isFromPackage,
      this.packageId,
      this.packageBookingId,
      this.isPackageServiceBooking,
      {super.key});
  final int categoryId;
  final ServiceModel? service;
  final int? optionId;
  final bool isFromPackage;
  final int? packageId;
  final int? packageBookingId;
  final bool isPackageServiceBooking;

  @override
  ConsumerState<DetailsForBooking> createState() => _DetailsForBookingState();
}

class _DetailsForBookingState extends ConsumerState<DetailsForBooking> {
  Future<void> _handleBookTask() async {
    ref.read(isLoadingBookingProvider.notifier).state = true;
    final bookingId = await ref.read(taskServiceProvider).bookTask(
          context: context,
          categoryId: widget.categoryId,
          serviceId: widget.service?.id,
          optionId: widget.optionId,
          isFromPackage: widget.isFromPackage,
          packageId: widget.packageId,
          packageBookingId: widget.packageBookingId,
        );
    ref.read(isLoadingBookingProvider.notifier).state = false;
    if (bookingId != null) {
      // Navigator.push(
      //     context,
      //     MaterialPageRoute(
      //         builder: (context) => BookingConfirmedScreen(
      //               bookingId: bookingId,
      //               isPackage: widget.isFromPackage,
      //             )));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final bookingData = ref.watch(bookingProvider);
    final isLoading = ref.watch(isLoadingBookingProvider);
    return Column(
      children: [
        if (widget.isFromPackage == false) ...[
          TaskInfoCard(
              icon: Icons.person_outline_outlined,
              title: "Booking for",
              subTitle: "${bookingData.name} | +91 ${bookingData.phoneNumber}",
              onTap: () {
                showDialog(
                    context: context,
                    builder: (dialogContext) =>
                        Builder(builder: (builderContext) {
                          final isTablet =
                              ResponsiveBreakpoints.of(builderContext)
                                  .smallerThan(DESKTOP);
                          return CommonWebModalSheet(
                              child: SizedBox(
                                  width: isTablet
                                      ? MediaQuery.of(builderContext)
                                              .size
                                              .width *
                                          0.8
                                      : MediaQuery.of(builderContext)
                                              .size
                                              .width *
                                          0.35,
                                  child: const UserDetailsModelSheet()));
                        }));
              }),
          verticalSpaceRegular,
          TaskInfoCard(
              icon: Icons.location_on_outlined,
              title: "Address",
              subTitle: bookingData.address?.addressName ?? '',
              description:
                  AppUtils.formatAddress(bookingData.address ?? AddressModel()),
              onTap: () {
                showDialog(
                    context: context,
                    builder: (dialogContext) =>
                        Builder(builder: (builderContext) {
                          final isTablet =
                              ResponsiveBreakpoints.of(builderContext)
                                  .smallerThan(DESKTOP);
                          return CommonWebModalSheet(
                              child: SizedBox(
                                  width: isTablet
                                      ? MediaQuery.of(builderContext)
                                              .size
                                              .width *
                                          0.6
                                      : MediaQuery.of(builderContext)
                                              .size
                                              .width *
                                          0.35,
                                  height: MediaQuery.of(builderContext)
                                          .size
                                          .height *
                                      0.5,
                                  child: const SavedAddressModelSheet()));
                        }));
              }),
          verticalSpaceRegular,
          TaskInfoCard(
              icon: Icons.calendar_today_outlined,
              title: "Task scheduled for",
              subTitle: bookingData.taskSchedule != null
                  ? AppUtils.formatScheduleDateTime(bookingData.taskSchedule!)
                  : 'Choose a date to schedule',
              onTap: () {
                showDialog(
                    context: context,
                    builder: (dialogContext) =>
                        Builder(builder: (builderContext) {
                          final isTablet =
                              ResponsiveBreakpoints.of(builderContext)
                                  .smallerThan(DESKTOP);
                          return const TaskScheduleModelSheet();
                        }));
              }),
        ],
        verticalSpaceRegular,
        PaymentRow(
          isLoading: isLoading,
          isFromPackage: widget.isFromPackage,
          bookingData: bookingData,
          onTap: bookingData.taskSchedule != null || widget.isFromPackage
              ? _handleBookTask
              : null,
          isPackageServiceBooking: widget.isPackageServiceBooking,
        ),
        verticalSpaceMediumLarge,
        const ServiceAgreementList(),
        verticalSpaceMedium,
        const CancellationPolicyWidget(),
      ],
    );
  }
}

class PaymentRow extends StatelessWidget {
  const PaymentRow(
      {super.key,
      required this.isLoading,
      required this.isFromPackage,
      required this.bookingData,
      required this.onTap,
      required this.isPackageServiceBooking});
  final bool isLoading;
  final bool isFromPackage;
  final BookingData bookingData;
  final Function()? onTap;
  final bool isPackageServiceBooking;

  @override
  Widget build(BuildContext context) {
    final shouldHidePaymentRow = isPackageServiceBooking &&
        (bookingData.priceBreakdown?.toPay == null ||
            (bookingData.priceBreakdown?.toPay ?? 0) <= 0);
    return TaskInfoCard(
      icon: Icons.account_balance_wallet_rounded,
      isPay: true,
      widget: GestureDetector(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: bookingData.taskSchedule != null || isFromPackage
              ? BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  gradient: const LinearGradient(
                    colors: [Color(0xff61007D), Color(0xffB000E3)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ))
              : BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: AppColors.thirdColor,
                ),
          child: Center(
              child: isLoading
                  ? const SizedBox(
                      width: 25,
                      height: 25,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      shouldHidePaymentRow
                          ? "Book Now"
                          : "Pay ₹${bookingData.priceBreakdown?.toPay?.toStringAsFixed(0) ?? '0'}",
                      style: appTextTheme.labelMedium
                          ?.copyWith(color: Colors.white),
                    )),
        ),
      ),
      onTap: () {},
    );
  }
}
