import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/constants/prefs_keys.dart';
import 'package:bookmytask/core/provider/is_loading_provider.dart';
import 'package:bookmytask/core/provider/shared_prefs_provider.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/common_model_sheet.dart';
import 'package:bookmytask/feature/payment/screen/paymentScreen.dart';
import 'package:bookmytask/feature/profile/repository/profile_repository.dart';
import 'package:bookmytask/feature/service/screens/web_service_booking_page.dart';
import 'package:bookmytask/feature/task/models/addons_model.dart';
import 'package:bookmytask/feature/task/models/booking_data.dart';
import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:bookmytask/feature/task/models/service_price_breakdown.dart';
import 'package:bookmytask/feature/task/service/task_service.dart';
import 'package:bookmytask/feature/task/widgets/add_note_modelsheet_widget.dart';
import 'package:bookmytask/feature/task/widgets/add_task_web.dart';
import 'package:bookmytask/feature/task/widgets/booking_confimation_section.dart';
import 'package:bookmytask/feature/task/widgets/cancellation_policy_widget.dart';
import 'package:bookmytask/feature/task/widgets/club_card_task.dart';
import 'package:bookmytask/feature/user/model/address_model.dart';
import 'package:bookmytask/feature/user/repository/user_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../core/constants/paths.dart';
import '../../../core/router/app_router.gr.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/symmetric_padding.dart';
import '../../home/widgets/task_card.dart';
import '../widgets/add_task.dart';
import '../widgets/billing_section_widget.dart';
import '../widgets/selected_addons_display.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/booking_notifier.dart';

class CartPage extends ConsumerStatefulWidget {
  CartPage(
      {this.optionId,
      this.service,
      this.selectedAddons,
      this.canEditAddons = true,
      this.packageId,
      this.isFromPackage = false,
      this.isPackageServiceBooking = false,
      required this.categoryId,
      this.packageBookingId,
      super.key});
  final ServiceModel? service;
  final int? optionId;
  final List<AddOnModel>? selectedAddons;
  final bool canEditAddons;
  final int? packageId;
  final bool isFromPackage;
  final bool isPackageServiceBooking;
  final int categoryId;
  final int? packageBookingId;

  @override
  ConsumerState<CartPage> createState() => _YourTaskListState();
}

class _YourTaskListState extends ConsumerState<CartPage> {
  final ValueNotifier<bool> _isLoadingNotifier = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeBookingData();
    });
  }

  Future<void> updatePersonalInfo() async {
    final userId = ref.read(prefsProvider).getString(PrefKeys.userId);
    if (userId != null) {
      final userDetails =
          await ref.read(userRepositoryProvider).fetchUserDetails(userId);
      final addressDetails =
          await ref.read(profileRepositoryProvider).fetchAddress(userId);
      if (addressDetails.isRight()) {
        ref.read(bookingProvider.notifier).updateAddress(
            addressDetails.fold((l) => AddressModel(), (r) => r[0]));
      }
      if (userDetails.isRight()) {
        ref.read(bookingProvider.notifier).updateNameAndPhoneNumber(
            userDetails.fold((l) => '', (r) => r.name ?? ''),
            userDetails.fold((l) => '', (r) => r.phoneNumber ?? ''));
      }
    }
  }

  Future<void> _initializeBookingData() async {
    ref.read(isLoadingProvider.notifier).state = true;
    ref.read(bookingProvider.notifier).reset();

    if (widget.selectedAddons != null) {
      for (final addon in widget.selectedAddons!) {
        ref.read(bookingProvider.notifier).toggleAddon(addon);
      }
    }
    await updatePersonalInfo();
    await updatePriceBreakdown();
    ref.read(isLoadingProvider.notifier).state = false;
  }

  Future<void> updatePriceBreakdown() async {
    await ref.read(taskServiceProvider).updatePriceBreakdown(
        serviceId: widget.service?.id.toString(),
        optionId: widget.optionId,
        isFromPackage: widget.isFromPackage,
        packageId: widget.packageId,
        isPackageServiceBooking: widget.isPackageServiceBooking);
  }

  Future<void> _handleBookTask() async {
    if (_isLoadingNotifier.value) return;

    _isLoadingNotifier.value = true;

    final bookingId = await ref.read(taskServiceProvider).bookTask(
        categoryId: widget.categoryId,
        serviceId: widget.service?.id,
        optionId: widget.optionId,
        isFromPackage: widget.isFromPackage,
        packageId: widget.packageId,
        packageBookingId: widget.packageBookingId,
        context: context);

    _isLoadingNotifier.value = false;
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
    final isLoading = ref.watch(isLoadingProvider);
    final isDesktop = ResponsiveBreakpoints.of(context).largerThan(TABLET);
    final isTablet = ResponsiveBreakpoints.of(context).between(MOBILE, DESKTOP);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: isDesktop
            ? WebCartPage(
                canEditAddons: widget.canEditAddons,
                isLoading: isLoading,
                service: widget.service ?? ServiceModel(),
                categoryId: widget.categoryId,
                isFromPackage: widget.isFromPackage,
                optionId: widget.optionId,
                packageId: widget.packageId,
                packageBookingId: widget.packageBookingId,
                isPackageServiceBooking: widget.isPackageServiceBooking,
              )
            : isLoading
                ? const Center(child: CircularProgressIndicator())
                : Column(
                    children: [
                      Expanded(
                        child: ScrollConfiguration(
                          behavior: ScrollConfiguration.of(context)
                              .copyWith(overscroll: false),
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
                                          // final currentRoute =
                                          //     context.router.current.name;
                                          // if (currentRoute != ProfileRoute.name) {
                                          //   context.router
                                          //       .replaceAll([const ProfileRoute()]);
                                          // }
                                          context.router.push(BottomNavBarRoute(
                                              currentIndex: 2));
                                        },
                                        child: const Icon(
                                          Icons.person_outline_outlined,
                                          color: Color.fromARGB(255, 0, 0, 0),
                                        ),
                                      )
                                    ],
                                  ),
                                  verticalSpaceRegular,
                                  TaskDetailsListtile(
                                      service: widget.service,
                                      canEditAddons: widget.canEditAddons,
                                      categoryId: widget.categoryId),
                                  verticalSpaceRegular,
                                  const ClubCardTask(),
                                  verticalSpaceRegular,
                                  widget.isFromPackage
                                      ? const SizedBox.shrink()
                                      : NoteTakeWidget(
                                          hasNote: hasNote,
                                          bookingData: bookingData),
                                  verticalSpaceRegular,
                                  Text(
                                    "Tasks often booked together",
                                    style: appTextTheme.bodyMedium?.copyWith(
                                        fontSize: 20, color: AppColors.primary),
                                  ),
                                  verticalSpaceRegular,
                                  const otherServicesList(),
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

                                  // Hide BillingSection if isPackageServiceBooking is true and pricing is 0
                                  (widget.isPackageServiceBooking && (breakdownPrice?.toPay == null || (breakdownPrice?.toPay ?? 0) <= 0))
                                      ? const SizedBox.shrink()
                                      : BillingSection(
                                          breakDownPrice:
                                              breakdownPrice ?? BreakDownPrice(),
                                        ),
                                  verticalSpaceRegular,
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      PaymentButton(
                        bookingData: bookingData,
                        isLoadingNotifier: _isLoadingNotifier,
                        handleBookTask: _handleBookTask,
                        isPackageServiceBooking: widget.isPackageServiceBooking,
                      ),
                    ],
                  ),
      ),
    );
  }
}

class otherServicesList extends StatelessWidget {
  const otherServicesList({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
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
    );
  }
}

class NoteTakeWidget extends StatelessWidget {
  const NoteTakeWidget({
    super.key,
    required this.hasNote,
    required this.bookingData,
  });

  final bool hasNote;
  final BookingData bookingData;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) => AddNoteModelSheet(isUpdate: hasNote),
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
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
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
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  hasNote
                      ? Text(
                          bookingData.notes ?? '',
                          style: appTextTheme.titleSmall?.copyWith(),
                        )
                      : const SizedBox.shrink(),
                  Text(
                    hasNote
                        ? "Update note for the Service Executive"
                        : "Add a note for the Service Executive",
                    style: appTextTheme.titleSmall
                        ?.copyWith(color: AppColors.secondary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TaskDetailsListtile extends ConsumerWidget {
  const TaskDetailsListtile(
      {required this.service,
      this.canEditAddons = true,
      required this.categoryId,
      super.key});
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
                 verticalSpaceTiny ,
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
                          '  |  ',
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
                  ],
                ),
              ),
              Text(
                service?.price != null && service!.price! > 0 
                    ? '₹${service!.price!.toInt()}'
                    : '',
                style: appTextTheme.headlineSmall
                    ?.copyWith(color: AppColors.secondary, fontSize: 18),
              ),
            ],
          ),
          isMobile ? verticalSpaceTiny : verticalSpaceSmall,
          canEditAddons
              ? Row(
                children: [
                  const Icon(
                    Icons.electrical_services_rounded,
                    color: Colors.transparent,
                  ),
                  horizontalSpaceSmall,
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SelectedAddonsDisplay(
                            showTitle: true,
                            title: "Selected Add-ons",
                            showPrice: true,
                          ),
                          InkWell(
                            onTap: () async {
                              final bookingData = ref.read(bookingProvider);
                              List<AddOnModel>? result;
                              if (kIsWeb) {
                                result = await showDialog<List<AddOnModel>>(
                                  context: context,
                                  builder: (context) => CommonWebModalSheet(
                                    child: IntrinsicWidth(
                                      child: IntrinsicHeight(
                                        child: AddTaskWebModelSheet(
                                          service: service,
                                          isYourTaskList: true,
                                          currentAddons: bookingData.addons,
                                          categoryId: categoryId,
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              } else {
                                result = await showModalBottomSheet<
                                    List<AddOnModel>>(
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
                              }

                              if (result != null) {
                                ref
                                    .read(bookingProvider.notifier)
                                    .resetAddons();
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
                          ),
                        ],
                      ),
                  ),
                ],
              )
              : const SizedBox.shrink(),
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

class PaymentButton extends StatelessWidget {
  const PaymentButton(
      {super.key,
      required this.bookingData,
      required this.isLoadingNotifier,
      required this.handleBookTask,
      this.isPackageServiceBooking = false});
  final BookingData bookingData;
  final ValueNotifier<bool> isLoadingNotifier;
  final Function()? handleBookTask;
  final bool isPackageServiceBooking;

  @override
  Widget build(BuildContext context) {
    final shouldHidePaymentRow = isPackageServiceBooking && 
                                (bookingData.priceBreakdown?.toPay == null || 
                                 (bookingData.priceBreakdown?.toPay ?? 0) <= 0);

    return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 24.0, horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(30), topRight: Radius.circular(30)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 8.0,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            shouldHidePaymentRow
                ? const SizedBox.shrink()
                : Row(
                    children: [
                      // SvgPicture.asset(SvgPaths.visaColor),
                      horizontalSpaceSmall,
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Pay ₹${bookingData.priceBreakdown?.toPay ?? '0'}",
                            style: appTextTheme.headlineSmall
                                ?.copyWith(fontSize: 16, color: Colors.black),
                          ),
                          // Row(
                          //   children: [
                          //     Text("DBS Debit",
                          //         style: appTextTheme.displaySmall?.copyWith(
                          //             fontSize: 14, color: AppColors.secondary)),
                          //     const Icon(
                          //       Icons.keyboard_arrow_up,
                          //     )
                          //   ],
                          // ),
                          // Text("**** 3448",
                          //     style: appTextTheme.displaySmall?.copyWith(
                          //         fontSize: 14, color: AppColors.secondary))
                        ],
                      ),
                    ],
                  ),
            // !shouldHidePaymentRow?  const SizedBox.shrink() :  const Spacer()  ,
            Flexible(
              fit:shouldHidePaymentRow? FlexFit.tight: FlexFit.loose,
              child: ValueListenableBuilder<bool>(
                  valueListenable: isLoadingNotifier,
                  builder: (context, isLoading, _) {
                    return ElevatedButton(
                        onPressed: isLoading ? null : handleBookTask,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 40.0),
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
            ),
          ],
        ));
  }
}
