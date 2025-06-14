import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/app_utiles.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/gradient_text_widget.dart';
import 'package:bookmytask/feature/payment/screen/paymentScreen.dart';
import 'package:bookmytask/feature/profile/provider/fetch_address_provider.dart';
import 'package:bookmytask/feature/task/models/addons_model.dart';
import 'package:bookmytask/feature/task/models/booking_model.dart';
import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:bookmytask/feature/task/models/service_price_breakdown.dart';
import 'package:bookmytask/feature/task/providers/fetch_price_breakdown.dart';
import 'package:bookmytask/feature/task/repositories/task_repository.dart';
import 'package:bookmytask/feature/task/screens/Booking_confirmed_screen.dart';
import 'package:bookmytask/feature/task/widgets/add_note_modelsheet_widget.dart';
import 'package:bookmytask/feature/task/widgets/sub_widget/saved_address_task_widget.dart';
import 'package:bookmytask/feature/task/widgets/sub_widget/task_schedule_widget.dart';
import 'package:bookmytask/feature/task/widgets/sub_widget/user_details_task_widget.dart';
import 'package:bookmytask/feature/user/provider/fetch_user_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../core/constants/paths.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/symmetric_padding.dart';
import '../../home/widgets/task_card.dart';
import '../providers/fetch_booking_confirmed.dart';
import '../widgets/add_task.dart';
import '../widgets/billing_section_widget.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/booking_notifier.dart';

class YourTaskList extends ConsumerStatefulWidget {
  const YourTaskList(
      {this.optionId,
      this.service,
      this.selectedAddons,
      this.canEditAddons = true,
      this.packageId,
      this.isFromPackage = false,
      required this.categoryId,
      super.key});
  final ServiceModel? service;
  final int? optionId;
  final List<AddOnModel>? selectedAddons;
  final bool canEditAddons;
  final int? packageId;
  final bool isFromPackage;
  final int categoryId;

  @override
  ConsumerState<YourTaskList> createState() => _YourTaskListState();
}

class _YourTaskListState extends ConsumerState<YourTaskList> {
  final ValueNotifier<bool> _isLoadingNotifier = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeBookingData();
    });
  }

  Future<void> _initializeBookingData() async {
    ref.read(bookingProvider.notifier).reset();

    if (widget.selectedAddons != null) {
      for (final addon in widget.selectedAddons!) {
        ref.read(bookingProvider.notifier).toggleAddon(addon);
      }
    }
    await updatePriceBreakdown();
  }

  Future<void> updatePriceBreakdown() async {
    final bookingData = ref.read(bookingProvider);
    final optionId = widget.optionId?.toString();
    final serviceId = widget.service?.id.toString() ?? '';
    final addonIds = bookingData.addons.map((a) => a.id.toString()).toList();

    try {
      BreakDownPrice breakdown;

      if (widget.isFromPackage && widget.packageId != null) {
        breakdown = await ref.read(breakdownPriceProvider((
          serviceId,
          addonIds.isEmpty ? [] : addonIds,
          optionId,
          "PACKAGE",
          widget.packageId.toString()
        )).future);
      } else {
        breakdown = await ref.read(breakdownPriceProvider((
          serviceId,
          addonIds.isEmpty ? [] : addonIds,
          optionId,
          "SERVICE",
          null
        )).future);
      }
      ref.read(bookingProvider.notifier).updatePriceBreakdown(breakdown);
    } catch (e) {
      print('Error updating price breakdown in YourTaskList: $e');
    }
  }

  @override
  void dispose() {
    _isLoadingNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bookingData = ref.watch(bookingProvider);
    final breakdownPrice = bookingData.priceBreakdown;
    final hasNote = bookingData.notes != null && bookingData.notes!.isNotEmpty;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: ScrollConfiguration(
                behavior:
                    ScrollConfiguration.of(context).copyWith(overscroll: false),
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: SymmetricPadding(
                    vertical: 22,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            InkWell(
                                onTap: () {
                                  Navigator.pop(context);
                                },
                                child: const Icon(
                                  Icons.keyboard_arrow_left,
                                  color: AppColors.secondary,
                                )),
                            horizontalSpaceTiny,
                            Text(
                              "Your task list",
                              style: appTextTheme.titleSmall,
                            ),
                            const Spacer(),
                            InkWell(
                              onTap: () {
                                final currentRoute =
                                    context.router.current.name;
                                if (currentRoute != ProfileRoute.name) {
                                  context.router
                                      .replaceAll([const ProfileRoute()]);
                                }
                              },
                              child: const Icon(
                                Icons.person_outline_outlined,
                                color: AppColors.secondary,
                              ),
                            )
                          ],
                        ),
                        verticalSpaceRegular,
                        TaskDetailsSection(
                            service: widget.service,
                            canEditAddons: widget.canEditAddons,
                            categoryId: widget.categoryId),
                        verticalSpaceRegular,
                        const ClubCardTask(),
                        verticalSpaceRegular,
                        widget.isFromPackage
                            ? const SizedBox.shrink()
                            : InkWell(
                                onTap: () {
                                  showModalBottomSheet(
                                    context: context,
                                    isScrollControlled: true,
                                    backgroundColor: Colors.transparent,
                                    builder: (context) =>
                                        AddNoteModelSheet(isUpdate: hasNote),
                                  );
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: const Color(0xffF2F2F2),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 12, vertical: 6),
                                        decoration: const BoxDecoration(
                                          color: Color(0xffD9D9D9),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.edit_outlined,
                                          color: AppColors.secondary,
                                        ),
                                      ),
                                      horizontalSpaceSmall,
                                      Text(
                                        hasNote
                                            ? "Update note for the Service Executive"
                                            : "Add a note for the Service Executive",
                                        style: appTextTheme.titleSmall
                                            ?.copyWith(
                                                color: AppColors.secondary),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                        verticalSpaceRegular,
                        Text(
                          "Tasks often booked together",
                          style: appTextTheme.bodyMedium?.copyWith(
                              fontSize: 20, color: AppColors.primary),
                        ),
                        verticalSpaceRegular,
                        SizedBox(
                          height: 230,
                          child: ListView.builder(
                            physics: const BouncingScrollPhysics(),
                            scrollDirection: Axis.horizontal,
                            itemCount: 10,
                            itemBuilder: (context, index) {
                              return const Padding(
                                padding: EdgeInsets.only(right: 16.0),
                                child: SizedBox(
                                  width: 160,
                                  child: TaskCard(
                                    isMobile: true,
                                    isDiscounted: false,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        verticalSpaceRegular,
                        widget.isFromPackage
                            ? const SizedBox.shrink()
                            : const BookingConfirmationSection(),
                        verticalSpaceRegular,
                        const Divider(
                          color: AppColors.secondary,
                        ),
                        verticalSpaceRegular,
                        const CancellationPolicyWidget(),
                        verticalSpaceRegular,
                        BillingSection(
                          breakDownPrice: breakdownPrice ?? BreakDownPrice(),
                        ),
                        verticalSpaceLarge
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(vertical: 24.0, horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 8.0,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    _pay(
                        price: "${bookingData.priceBreakdown?.toPay}",
                        onTap: () {
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => const PaymentScreen()));
                        }),
                    const Spacer(),
                    ValueListenableBuilder<bool>(
                        valueListenable: _isLoadingNotifier,
                        builder: (context, isLoading, _) {
                          return ElevatedButton(
                              onPressed: isLoading
                                  ? null
                                  : () {
                                      _isLoadingNotifier.value = true;

                                      final bookingData =
                                          ref.read(bookingProvider);
                                      final userDetails = ref
                                          .read(fetchCurrentUserProvider)
                                          .value;
                                      final addresses =
                                          ref.read(addressProvider).value;

                                      // Validate schedule date is selected (only for regular services, not packages)
                                      if (!widget.isFromPackage &&
                                          bookingData.taskSchedule == null) {
                                        _isLoadingNotifier.value = false;
                                        Fluttertoast.showToast(
                                            msg:
                                                'Please select a date and time to schedule the task',
                                            toastLength: Toast.LENGTH_SHORT,
                                            gravity: ToastGravity.BOTTOM,
                                            timeInSecForIosWeb: 1,
                                            backgroundColor: Colors.red,
                                            textColor: Colors.white,
                                            fontSize: 16.0);
                                        return;
                                      }

                                      // Validate price breakdown is available
                                      if (bookingData.priceBreakdown == null) {
                                        _isLoadingNotifier.value = false;
                                        Fluttertoast.showToast(
                                            msg:
                                                'Price breakdown not available. Please try again.',
                                            toastLength: Toast.LENGTH_SHORT,
                                            gravity: ToastGravity.BOTTOM,
                                            timeInSecForIosWeb: 1,
                                            backgroundColor: Colors.red,
                                            textColor: Colors.white,
                                            fontSize: 16.0);
                                        return;
                                      }

                                      final name =
                                          bookingData.name?.isNotEmpty == true
                                              ? bookingData.name
                                              : userDetails?.name;

                                      final phone =
                                          bookingData.phoneNumber?.isNotEmpty ==
                                                  true
                                              ? bookingData.phoneNumber
                                              : userDetails?.phoneNumber;

                                      final addressId =
                                          bookingData.address?.id ??
                                              (addresses != null &&
                                                      addresses.isNotEmpty
                                                  ? addresses[0].id
                                                  : null);

                                      print("Schedule time:===== ${bookingData.taskSchedule}");
                                      final booking = BookingModel(
                                        categoryId: widget.categoryId,
                                        serviceId: widget.service?.id,
                                        addressId: addressId,
                                        scheduleSlot: bookingData.taskSchedule,
                                        note: bookingData.notes,
                                        name: name,
                                        phone: phone,
                                        pricingBreakdown:
                                            bookingData.priceBreakdown!,
                                      );
                                      print("Schedule timess:===== ${booking.toJson()}");

                                      // Check if this is a package booking
                                      if (widget.isFromPackage &&
                                          widget.packageId != null) {
                                        // For packages, call bookPackageApi
                                        print(
                                            "🎯 Booking PACKAGE with packageId: ${widget.packageId}");
                                        ref
                                            .read(taskRepositoryProvider)
                                            .bookPackageApi(
                                              packageId: widget.packageId!,
                                              selectedServiceOptionId:
                                                  widget.optionId,
                                              pricingBreakdown:
                                                  bookingData.priceBreakdown!,
                                            )
                                            .then((r) => r.fold(
                                                  (failure) {
                                                    ref.invalidate(
                                                        fetchAllServiceBookingProvider);
                                                    _isLoadingNotifier.value =
                                                        false;
                                                    Fluttertoast.showToast(
                                                        msg:
                                                            'Package booking failed: ${failure.message}',
                                                        toastLength:
                                                            Toast.LENGTH_SHORT,
                                                        gravity:
                                                            ToastGravity.BOTTOM,
                                                        timeInSecForIosWeb: 1,
                                                        backgroundColor:
                                                            Colors.red,
                                                        textColor: Colors.white,
                                                        fontSize: 16.0);
                                                  },
                                                  (bookingId) {
                                                    _isLoadingNotifier.value =
                                                        false;
                                                    ref
                                                        .read(bookingProvider
                                                            .notifier)
                                                        .reset();

                                                    Navigator.push(
                                                        context,
                                                        MaterialPageRoute(
                                                            builder: (context) =>
                                                                BookingConfirmedScreen(
                                                                  bookingId:
                                                                      bookingId,
                                                                  isPackage:
                                                                      true,
                                                                )));
                                                  },
                                                ));
                                      } else {
                                        // For regular services, call addBookingApi
                                        print("🎯 Booking SERVICE");
                                        ref
                                            .read(taskRepositoryProvider)
                                            .addBookingApi(booking: booking)
                                            .then((r) => r.fold(
                                                  (failure) {
                                                    ref.invalidate(
                                                        fetchAllServiceBookingProvider);
                                                    _isLoadingNotifier.value =
                                                        false;
                                                    Fluttertoast.showToast(
                                                        msg:
                                                            'Booking failed: ${failure.message}',
                                                        toastLength:
                                                            Toast.LENGTH_SHORT,
                                                        gravity:
                                                            ToastGravity.BOTTOM,
                                                        timeInSecForIosWeb: 1,
                                                        backgroundColor:
                                                            Colors.red,
                                                        textColor: Colors.white,
                                                        fontSize: 16.0);
                                                  },
                                                  (booking) {
                                                    _isLoadingNotifier.value =
                                                        false;
                                                    ref
                                                        .read(bookingProvider
                                                            .notifier)
                                                        .reset();

                                                    Navigator.push(
                                                        context,
                                                        MaterialPageRoute(
                                                            builder: (context) =>
                                                                BookingConfirmedScreen(
                                                                  bookingId:
                                                                      booking
                                                                          .id,
                                                                  isPackage:
                                                                      false,
                                                                )));
                                                  },
                                                ));
                                      }
                                    },
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 40.0),
                                child: isLoading
                                    ? const SizedBox(
                                        height: 20,
                                        width: 20,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2.0,
                                        ),
                                      )
                                    : Text(
                                        "Book task",
                                        style: appTextTheme.bodyMedium,
                                      ),
                              ));
                        }),
                  ],
                ))
          ],
        ),
      ),
    );
  }

  Widget _pay({required String price, required Function()? onTap}) {
    return InkWell(
      onTap: onTap,
      child: Row(
        children: [
          SvgPicture.asset(SvgPaths.visaColor),
          horizontalSpaceSmall,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Pay ₹$price using",
                style: appTextTheme.headlineSmall
                    ?.copyWith(fontSize: 16, color: Colors.black),
              ),
              Row(
                children: [
                  Text("DBS Debit",
                      style: appTextTheme.displaySmall
                          ?.copyWith(fontSize: 14, color: AppColors.secondary)),
                  const Icon(
                    Icons.keyboard_arrow_up,
                  )
                ],
              ),
              Text("**** 3448",
                  style: appTextTheme.displaySmall
                      ?.copyWith(fontSize: 14, color: AppColors.secondary))
            ],
          ),
        ],
      ),
    );
  }
}

class TaskDetailsSection extends ConsumerWidget {
  const TaskDetailsSection(
      {required this.service, this.canEditAddons = true, required this.categoryId, super.key});
  final ServiceModel? service;
  final bool canEditAddons;
  final int categoryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
    final bookingData = ref.watch(bookingProvider);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0XFFF2F2F2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.electrical_services_rounded,
                color: Color(0xffD9D9D9),
              ),
              horizontalSpaceSmall,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      maxLines: 3,
                      overflow: TextOverflow.visible,
                      service?.name ?? 'Electrical Service',
                      style: appTextTheme.titleSmall
                          ?.copyWith(color: AppColors.primary, fontSize: 18),
                    ),
                    isMobile ? verticalSpaceTiny : verticalSpaceSmall,
                    Row(
                      children: [
                        Text(
                          service?.type ?? 'Inspection visit',
                          style: appTextTheme.headlineSmall?.copyWith(
                            fontSize: isMobile ? 14 : 16,
                            color: const Color(0xFF6A6A6A),
                          ),
                        ),
                        Text(
                          ' | ',
                          style: appTextTheme.headlineSmall?.copyWith(
                            fontSize: isMobile ? 14 : 16,
                            color: const Color(0xFF6A6A6A),
                          ),
                        ),
                        Text(
                          '${service?.price ?? 1} hour',
                          style: appTextTheme.headlineSmall?.copyWith(
                            fontSize: isMobile ? 14 : 16,
                            color: const Color(0xFF6A6A6A),
                          ),
                        ),
                      ],
                    ),
                    isMobile ? verticalSpaceTiny : verticalSpaceSmall,
                    canEditAddons
                        ? InkWell(
                            onTap: () async {
                              final bookingData = ref.read(bookingProvider);
                              final result =
                                  await showModalBottomSheet<List<AddOnModel>>(
                                context: context,
                                isScrollControlled: true,
                                backgroundColor: Colors.transparent,
                                builder: (context) => AddTaskModelSheet(
                                  service: service,
                                  isYourTaskList: true,
                                  currentAddons: bookingData.addons,
                                  categoryId: categoryId,
                                ),
                              );

                              if (result != null) {
                                ref.read(bookingProvider.notifier).reset();
                                for (final addon in result) {
                                  ref
                                      .read(bookingProvider.notifier)
                                      .toggleAddon(addon);
                                }

                                final parentState =
                                    context.findAncestorStateOfType<
                                        _YourTaskListState>();
                                await parentState?.updatePriceBreakdown();
                              }
                            },
                            child: Row(
                              children: [
                                Text(
                                  'Edit Add-ons',
                                  style: appTextTheme.titleSmall?.copyWith(
                                    fontSize: isTablet ? 16 : 14,
                                    color: AppColors.primary,
                                  ),
                                ),
                                isMobile
                                    ? horizontalSpaceTiny
                                    : horizontalSpaceSmall,
                                Icon(
                                  Icons.arrow_forward_ios,
                                  size: isMobile ? 16 : 12,
                                  color: AppColors.primary,
                                ),
                              ],
                            ),
                          )
                        : const SizedBox.shrink(),
                  ],
                ),
              ),
              Text(
                '₹${service?.price?.toInt() ?? 250}',
                style: appTextTheme.headlineSmall
                    ?.copyWith(color: AppColors.secondary, fontSize: 18),
              ),
              horizontalSpaceSmall,
              Icon(
                Icons.delete_outline,
                size: isMobile ? 20 : 22,
                color: isMobile
                    ? const Color(0xffD9D9D9)
                    : const Color(0xff6A6A6A),
              ),
            ],
          ),
          isMobile ? verticalSpaceRegular : verticalSpaceMedium,
          Text(
            "Please note: Your booking includes 1 hour of service. If the task requires more time, our taskman will inform you in advance, and you can settle any additional charges at that point.",
            style: appTextTheme.headlineSmall
                ?.copyWith(color: AppColors.secondary),
          )
        ],
      ),
    );
  }
}

class CancellationPolicyWidget extends StatelessWidget {
  const CancellationPolicyWidget({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Cancellation & reschedule policy',
          style:
              appTextTheme.titleSmall?.copyWith(color: const Color(0xff6A6A6A)),
        ),
        verticalSpaceRegular,
        Text(
          "You can cancel or reschedule for free if you do it more than 3 hours before the service or if a task man hasn't been assigned yet. If not, a fee will apply.",
          style: appTextTheme.headlineSmall?.copyWith(
            color: const Color(0xFF6A6A6A),
          ),
        ),
        TextButton(
          onPressed: () {},
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
          ),
          child: Text(
            'Learn more',
            style: appTextTheme.headlineSmall?.copyWith(
                color: const Color(0xFF6A6A6A),
                decoration: TextDecoration.underline),
          ),
        ),
      ],
    );
  }
}

class ClubCardTask extends StatelessWidget {
  const ClubCardTask({super.key});

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xff61007D),
            Color(0xffB000E3),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SvgPicture.asset(
                SvgPaths.bookMyTaskClubGroupIcon,
              ),
              isMobile
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Saved ₹ 120 with",
                          style: appTextTheme.bodyMedium
                              ?.copyWith(color: Colors.white),
                          softWrap: true,
                          overflow: TextOverflow.visible,
                        ),
                        verticalSpaceTiny,
                        GradientText(
                          text: "Club Membership",
                          style: appTextTheme.bodyMedium!.copyWith(
                            decoration: TextDecoration.underline,
                            decorationColor: const Color(0xFFF8AF3C),
                          ),
                          gradientColors: const [
                            Color(0xFFFFEA75),
                            Color(0xFFFEE66C),
                            Color(0xFFFDD84E),
                            Color(0xFFF8AF3C),
                            Color(0xFFBD7611),
                          ],
                        )
                      ],
                    )
                  : Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Flexible(
                            child: Text(
                              "Saved ₹ 120 with",
                              style: appTextTheme.bodyMedium
                                  ?.copyWith(color: Colors.white),
                            ),
                          ),
                          horizontalSpaceTiny,
                          Flexible(
                            child: GradientText(
                              text: "Club Membership",
                              style: appTextTheme.bodyMedium!.copyWith(
                                decoration: TextDecoration.underline,
                                decorationColor: const Color(0xFFF8AF3C),
                              ),
                              gradientColors: const [
                                Color(0xFFFFEA75),
                                Color(0xFFFEE66C),
                                Color(0xFFFDD84E), // #FDD84E
                                Color(0xFFF8AF3C), // #F8AF3C
                                Color(0xFFBD7611), // #BD7611
                              ],
                            ),
                          )
                        ],
                      ),
                    )
            ],
          ),
          verticalSpaceRegular,
          Divider(
            height: 0,
            thickness: isMobile ? 2 : 1,
            color: Colors.white,
          ),
          verticalSpaceRegular,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Added for ₹50 for 3 months",
                style: appTextTheme.bodyMedium?.copyWith(
                    color: Colors.white, fontSize: isMobile ? 14 : 18),
              ),
              Container(
                decoration: BoxDecoration(
                    color: Colors.purpleAccent.withOpacity(.4),
                    border: Border.all(color: Colors.white),
                    borderRadius: BorderRadius.circular(10)),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                      horizontal: isMobile ? 10 : 16, vertical: 16),
                  child: Text(
                    "Remove",
                    style: appTextTheme.headlineSmall
                        ?.copyWith(color: Colors.white),
                  ),
                ),
              )
            ],
          ),
        ],
      ),
    );
  }
}

class BookingConfirmationSection extends ConsumerWidget {
  const BookingConfirmationSection({super.key});

  Widget _taskInfoCard(BuildContext context, Widget icon, Widget details,
      void Function() onTap) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: const BoxDecoration(
            color: Color(0xffE5E5E5),
            shape: BoxShape.circle,
          ),
          child: Padding(
            padding: const EdgeInsets.all(4.0),
            child: icon,
          ),
        ),
        horizontalSpaceSmall,
        SizedBox(
          width: MediaQuery.of(context).size.width * .6,
          child: details,
        ),
        const Spacer(),
        InkWell(
          onTap: onTap,
          child: SvgPicture.asset(SvgPaths.editIcon),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userDetails = ref.watch(fetchCurrentUserProvider);
    final bookingData = ref.watch(bookingProvider);

    // Get the display name and phone from booking data if available, otherwise from userDetails
    final displayName = bookingData.name?.isNotEmpty == true
        ? bookingData.name
        : userDetails.value?.name ?? 'Add Name';
    final displayPhone = bookingData.phoneNumber?.isNotEmpty == true
        ? bookingData.phoneNumber
        : userDetails.value?.phoneNumber ?? 'Add Phone';

    return Column(
      children: [
        //COUPONS  code commented for now
        // Container(
        //   padding: const EdgeInsets.all(16),
        //   decoration: BoxDecoration(
        //     color: const Color(0xffF2F2F2),
        //     borderRadius: BorderRadius.circular(10),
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
        //           size: 20,
        //           color: AppColors.secondary,
        //         ),
        //       ),
        //       horizontalSpaceSmall,
        //       Text(
        //         "Apply coupons & offers",
        //         style: appTextTheme.titleSmall
        //             ?.copyWith(color: AppColors.secondary),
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
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xffF2F2F2),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            children: [
              _taskInfoCard(
                context,
                const Icon(
                  size: 20,
                  Icons.person_outline_outlined,
                  color: AppColors.secondary,
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Booking for',
                      style: appTextTheme.titleSmall,
                    ),
                    Text(
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      '$displayName | +91 $displayPhone',
                      style: appTextTheme.titleSmall
                          ?.copyWith(color: Colors.black),
                    ),
                  ],
                ),
                () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (context) => const UserDetailsModelSheet(),
                  );
                },
              ),
              verticalSpaceSmall,
              const Divider(
                color: AppColors.secondary,
              ),
              verticalSpaceSmall,
              _taskInfoCard(
                context,
                const Icon(
                  Icons.location_on_outlined,
                  size: 20,
                  color: AppColors.secondary,
                ),
                _buildAddressSection(ref),
                () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (context) => const SavedAddressModelSheet(),
                  );
                },
              ),
              verticalSpaceSmall,
              const Divider(
                color: AppColors.secondary,
              ),
              verticalSpaceSmall,
              _taskInfoCard(
                  context,
                  SvgPicture.asset(
                      height: 20, width: 20, SvgPaths.calenderClock),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Task scheduled for',
                          style: appTextTheme.titleSmall),
                      Text(
                        maxLines: 2,
                        overflow: TextOverflow.clip,
                        bookingData.taskSchedule != null
                            ? AppUtils.formatScheduleDateTime(
                                bookingData.taskSchedule!)
                            : 'Choose a date to schedule',
                        style: appTextTheme.titleSmall
                            ?.copyWith(color: Colors.black),
                      ),
                    ],
                  ), () {
                showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (context) => const TaskScheduleModelSheet());
              }),
            ],
          ),
        ),
        verticalSpaceMedium,
        const ServiceAgreementList()
      ],
    );
  }

  Widget _buildAddressSection(WidgetRef ref) {
    final bookingData = ref.watch(bookingProvider);
    final addresses = ref.watch(addressProvider);

    if (bookingData.address != null) {
      final address = bookingData.address!;
      final addressDetails = AppUtils.formatAddress(address);

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Address', style: appTextTheme.titleSmall),
          Text(
            address.addressName ?? 'Address',
            style: appTextTheme.titleSmall?.copyWith(color: Colors.black),
          ),
          Text(
            maxLines: 4,
            overflow: TextOverflow.clip,
            addressDetails,
            style: appTextTheme.bodySmall?.copyWith(color: AppColors.secondary),
          ),
        ],
      );
    }

    return addresses.when(
        data: (addressList) {
          if (addressList.isEmpty) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Address', style: appTextTheme.titleSmall),
                Text(
                  'Please add an address for service',
                  style: appTextTheme.bodySmall
                      ?.copyWith(color: AppColors.secondary),
                  maxLines: 4,
                  overflow: TextOverflow.clip,
                ),
              ],
            );
          }

          final latestAddress = addressList[0];
          final addressDetails = AppUtils.formatAddress(latestAddress);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Address', style: appTextTheme.titleSmall),
              Text(
                latestAddress.addressName ?? 'Address',
                style: appTextTheme.titleSmall?.copyWith(color: Colors.black),
              ),
              Text(
                maxLines: 4,
                overflow: TextOverflow.clip,
                addressDetails,
                style: appTextTheme.bodySmall
                    ?.copyWith(color: AppColors.secondary),
              ),
            ],
          );
        },
        loading: () => const CircularProgressIndicator(),
        error: (er, st) => Text(er.toString()));
  }
}

//                      Text((service?.finalPrice ?? 0).toStringAsFixed(2)),
class ServiceAgreementList extends StatelessWidget {
  const ServiceAgreementList({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);

    return Column(
      children: [
        Row(
          children: [
            SvgPicture.asset(
              SvgPaths.checkTaskAlt,
              height: isMobile ? 24 : 20,
              width: isMobile ? 24 : 20,
              color: AppColors.primary,
            ),
            horizontalSpaceSmall,
            Expanded(
                child: Text(
                    'I agree to provide a ladder and treat the service professional with respect.',
                    style: appTextTheme.headlineSmall
                        ?.copyWith(color: AppColors.secondary))),
          ],
        ),
        verticalSpaceSmall,
        Row(
          children: [
            SvgPicture.asset(
              SvgPaths.checkTaskAlt,
              height: isMobile ? 24 : 20,
              width: isMobile ? 24 : 20,
              color: AppColors.primary,
            ),
            horizontalSpaceSmall,
            Text('I solemnly ',
                style: appTextTheme.headlineSmall
                    ?.copyWith(color: AppColors.secondary)),
            Text("pledge to uphold dignity.",
                style: appTextTheme.headlineSmall?.copyWith(
                    color: AppColors.secondary,
                    decoration: TextDecoration.underline))
          ],
        ),
      ],
    );
  }
}
