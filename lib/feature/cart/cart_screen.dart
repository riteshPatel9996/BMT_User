import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/loader.dart';
import 'package:bookmytask/feature/cart/providers/fetch_cart_provider.dart';
import 'package:bookmytask/feature/cart/sub_screen/empty_cart_screen.dart';
import 'package:bookmytask/feature/cart/widgets/task_cart_details.dart';
import 'package:bookmytask/feature/task/models/booking_data.dart';
import 'package:bookmytask/feature/task/models/service_price_breakdown.dart';
import 'package:bookmytask/feature/task/providers/booking_notifier.dart';
import 'package:bookmytask/feature/task/widgets/add_note_modelsheet_widget.dart';
import 'package:bookmytask/feature/task/widgets/booking_confimation_section.dart';
import 'package:bookmytask/feature/task/widgets/cancellation_policy_widget.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../core/constants/paths.dart';
import '../../../core/router/app_router.gr.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/custom_checkbox.dart';
import '../../../core/widgets/symmetric_padding.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bookmytask/feature/profile/provider/fetch_wallet_balance_provider.dart';
import 'package:bookmytask/feature/bmt_club/provider/user_details_provider.dart';
import 'package:bookmytask/feature/user/model/address_model.dart';
import 'package:bookmytask/feature/cart/repository/cart_repository.dart';
import 'package:bookmytask/feature/cart/model/cart_model.dart';
import 'package:bookmytask/feature/cart/model/add_cart_item_model.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../core/constants/prefs_keys.dart';
import '../../core/provider/shared_prefs_provider.dart';
import '../home/widgets/task_card.dart';
import '../profile/repository/profile_repository.dart';
import '../service/screens/web_service_booking_page.dart';
import '../task/providers/coupon_provider.dart';
import '../task/widgets/billing_section_widget.dart';
import '../task/widgets/cart_widget/service_agrement.dart';
import '../task/widgets/club_card_task.dart';
import '../task/widgets/coupon_modal_sheet_widget.dart';
import '../user/repository/user_repository.dart';
import '../user/model/user_model_api.dart';
import '../task/service/task_service.dart';
import 'widgets/delete_confirmation_dialog.dart';

@RoutePage()
class CartScreenPage extends ConsumerStatefulWidget {
  const CartScreenPage({
    super.key,
  });

  @override
  ConsumerState<CartScreenPage> createState() => _YourTaskListState();
}

class _YourTaskListState extends ConsumerState<CartScreenPage> {
  final ValueNotifier<bool> isLoading = ValueNotifier<bool>(false);
  String? _note;
  bool _payNow = true;
  bool _useWallet = false;
  bool _isInitialLoad = true;

  @override
  void initState() {
    super.initState();
    // Pre-populate booking provider with existing user data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      updatePersonalInfo();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveBreakpoints.of(context).largerThan(TABLET);
    final cart = ref.watch(fetchCartProvider);
    final userDetailsMembership = ref.watch(userDetailsProvider);
    final userData = userDetailsMembership.value;
    final bookingData = ref.watch(bookingProvider);

    // Watch for changes in bookingProvider and update cart
    ref.listen<BookingData>(bookingProvider, (previous, next) {
      if (previous != null &&
          (previous.name != next.name ||
              previous.phoneNumber != next.phoneNumber ||
              previous.address?.id != next.address?.id ||
              previous.notes != next.notes ||
              previous.taskSchedule != next.taskSchedule)) {
        _updateCartFromBookingProvider(ref);
      }
    });

    // Initialize note from cart data
    if (cart.valueOrNull?.cart?.note != null &&
        cart.valueOrNull!.cart!.note != _note) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        setState(() {
          _note = cart.valueOrNull!.cart!.note;
        });
      });
    }

    final shouldShowLoader = _isInitialLoad && (cart.isLoading || userDetailsMembership.isLoading);

    if (shouldShowLoader) {
      return const Scaffold(body: CommonScreenNavLoader());
    }

    if (!cart.isLoading && !userDetailsMembership.isLoading && _isInitialLoad) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            _isInitialLoad = false;
          });
        }
      });
    }

    return cart.when(
        data: (cartData) {
          final hasPackageData = cartData.cart?.packageData != null;
          final hasServices = (cartData.cart?.serviceItems.isNotEmpty) == true;
          final hasPackageBookingData = cartData.cart?.packageBookingData != null;
          
          final isPurePackage = hasPackageData && !hasServices && !hasPackageBookingData;
          final isPackageServiceBooking = hasPackageBookingData;
          
          return (cartData.cart == null ||
                  (cartData.cart!.serviceItems.isEmpty &&
                      cartData.cart!.packageData == null &&
                      cartData.cart!.packageBookingData == null))
              ? const EmptyCartPage()
              : Scaffold(
                  body: SafeArea(
                    bottom: false,
                    child: isDesktop
                        ? WebCartPage(
                            cart: cartData,
                            isPackageServiceBooking: isPackageServiceBooking,
                            userData: userData ?? UserDetailsModel(),
                          )
                        : Column(
                            children: [
                              Expanded(
                                child: ScrollConfiguration(
                                  behavior: ScrollConfiguration.of(context)
                                      .copyWith(overscroll: false),
                                  child: SingleChildScrollView(
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
                                    child: SymmetricPadding(
                                      vertical: 22,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          header(context),
                                          verticalSpaceRegular,
                                          Container(
                                            padding: const EdgeInsets.all(16),
                                            decoration: BoxDecoration(
                                              color: const Color(0XFFF2F2F2),
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            child: Column(
                                              children: [
                                                Column(
                                                  children: [
                                                    TaskCartDetails(
                                                      serviceItems: isPackageServiceBooking
                                                          ? []
                                                          : (cartData.cart?.serviceItems ?? []),
                                                      addonsDetails: cartData
                                                          .cart?.addonsDetails,
                                                      packageData: cartData
                                                          .cart?.packageData,
                                                      packageBookingData: cartData
                                                          .cart?.packageBookingData,
                                                    ),
                                                  ],
                                                ),
                                                isPurePackage?
                                                Text(
                                                  """Your package includes all selected services and hours. To get started, head to your Packages and schedule your first task.""",
                                                  style: appTextTheme
                                                      .headlineSmall
                                                      ?.copyWith(
                                                      fontSize: kIsWeb ? 12 : 12.sp,
                                                      color: AppColors
                                                          .secondary),
                                                ) :
                                                Text(
                                                  """Please note:\nYour booking includes the minimum service duration mentioned for this task. If additional time or resources are required, our Taskman will update you in advance, and extra charges will be applied only upon your approval.""",
                                                  style: appTextTheme
                                                      .headlineSmall
                                                      ?.copyWith(
                                                    fontSize: kIsWeb ? 12 : 12.sp,
                                                          color: AppColors
                                                              .secondary),
                                                ),
                                              ],
                                            ),
                                          ),
                                          verticalSpaceMedium,

                                          // Only show ClubCardTask if user doesn't have membership
                                          if (userData?.membership == null ||
                                              userData?.membership?.name ==
                                                  "GENERAL") ...[
                                            const ClubCardTask(),
                                            verticalSpaceRegular,
                                          ],
                                          // Show note widget for normal services and package service bookings
                                          if (cartData.cart?.packageData == null || isPackageServiceBooking) ...[
                                            NoteTakeWidget(
                                              hasNote: _note != null &&
                                                  _note!.isNotEmpty,
                                              currentNote: _note,
                                              onNoteUpdated: (newNote) async {
                                                setState(() {
                                                  _note = newNote;
                                                });
                                                // Update cart with new note
                                                await _updateCartNote(
                                                    newNote, ref);
                                              },
                                            ),
                                          ],

                                          verticalSpaceMedium,
                                          if (cartData.cart?.packageData == null) ...[
                                            CouponWidgetCart(cart: cartData),
                                          ],
                                          // Show booking confirmation section for normal services and package service bookings
                                          if (cartData.cart?.packageData == null || isPackageServiceBooking) ...[
                                            BookingConfirmationSection(
                                              serviceIds: isPackageServiceBooking &&
                                                      cartData.cart?.packageBookingData != null &&
                                                      cartData.cart!.packageBookingData!.packageServiceId != null
                                                  ? [cartData.cart!.packageBookingData!.packageServiceId!]
                                                  : cartData.cart!.serviceItems
                                                      .map((item) => item.serviceId)
                                                      .toList(),
                                            ),
                                            verticalSpaceMedium,
                                          ],
                                          const ServiceAgreementList(),
                                          verticalSpaceRegular,

                                          const Divider(
                                            color: AppColors.secondary,
                                          ),
                                          verticalSpaceRegular,
                                          const CancellationPolicyWidget(),
                                          verticalSpaceRegular,
                                          BillingSection(
                                            breakDownPrice:
                                                cartData.cart?.pricingSummary ??
                                                    BreakDownPrice(),
                                          ),
                                          verticalSpaceRegular,
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              //payment button
                              BookTaskNewPaymentButton(
                                bookingData: bookingData,
                                isLoadingNotifier: isLoading,
                                handleBookTask: () => _handleBookTask(
                                    context, ref, cartData.cart),
                                isPackageServiceBooking: isPackageServiceBooking,
                                isPurePackage: isPurePackage,
                                payNow: _payNow,
                                useWallet: _useWallet,
                                onPayNowChanged: (value) {
                                  setState(() {
                                    _payNow = value;
                                    // Reset wallet usage when switching to Pay Later
                                    if (!value) {
                                      _useWallet = false;
                                    }
                                  });
                                },
                                onUseWalletChanged: (value) {
                                  // Add new callback
                                  setState(() {
                                    _useWallet = value;
                                  });
                                },
                              ),
                            ],
                          ),
                  ),
                );
        },
        error: (er, st) => Text(er.toString()),
        loading: () => const Scaffold(body: CommonScreenNavLoader()));
  }

  Widget header(BuildContext context) {
    return Row(
      children: [
        InkWell(
            onTap: () {
              if (mounted) {
                Navigator.pop(context);
              }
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
            // Check if the widget is still mounted before navigating
            if (mounted) {
              context.router.push(BottomNavBarRoute(currentIndex: 2));
            }
          },
          child: const Icon(
            Icons.person_outline_outlined,
            color: Color.fromARGB(255, 0, 0, 0),
          ),
        )
      ],
    );
  }

  Future<void> updatePersonalInfo() async {
    final userId = ref.read(prefsProvider).getString(PrefKeys.userId);
    if (userId != null) {
      try {
        final userDetails =
            await ref.read(userRepositoryProvider).fetchUserDetails(userId);
        final addressDetails =
            await ref.read(profileRepositoryProvider).fetchAddress(userId);

        // Extract user details
        String? userName;
        String? userPhone;
        AddressModel? address;

        if (userDetails.isRight()) {
          final user = userDetails.fold((l) => null, (r) => r);
          userName = user?.name;
          userPhone = user?.phoneNumber;
        }

        if (addressDetails.isRight()) {
          final addresses =
              addressDetails.fold((l) => <AddressModel>[], (r) => r);
          address = addresses.isNotEmpty ? addresses.first : null;
        }

        // Update bookingProvider with user details
        // The listener will handle updating the cart, so we don't need to do it here
        ref
            .read(bookingProvider.notifier)
            .updateNameAndPhoneNumber(userName ?? '', userPhone ?? '');
        if (address != null) {
          ref.read(bookingProvider.notifier).updateAddress(address);
        }
      } catch (e) {
        print('Error in updatePersonalInfo: $e');
      }
    }
  }

  Future<void> _updateCartNote(String? note, WidgetRef ref) async {
    try {
      final bookingData = ref.read(bookingProvider);
      final cart = ref.read(fetchCartProvider).value;

      final result = await ref.read(cartRepositoryProvider).updateCartInfo(
            cartInfo: CartInfo(
              name: bookingData.name,
              phone: bookingData.phoneNumber,
              addressId: bookingData.address?.id,
              note: note,
              scheduleSlot: bookingData.taskSchedule?.toIso8601String(),
              couponCode: cart?.cart?.couponCode,
              addMembership: cart?.cart?.addMembership ?? false,
            ),
          );

      result.fold(
        (failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to update note: ${failure.message}'),
              backgroundColor: Colors.red,
            ),
          );
        },
        (success) {
          // Refresh cart data
          ref.invalidate(fetchCartProvider);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Note updated successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        },
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error updating note: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _updateCartFromBookingProvider(WidgetRef ref) async {
    try {
      final bookingData = ref.read(bookingProvider);
      final cart = ref.read(fetchCartProvider).value;

      final result = await ref.read(cartRepositoryProvider).updateCartInfo(
            cartInfo: CartInfo(
              name: bookingData.name,
              phone: bookingData.phoneNumber,
              addressId: bookingData.address?.id,
              note: bookingData
                  .notes, // Use the note from bookingProvider directly
              scheduleSlot: bookingData.taskSchedule?.toIso8601String(),
              couponCode: cart?.cart?.couponCode,
              addMembership: cart?.cart?.addMembership ?? false,
            ),
          );

      result.fold(
        (failure) {
          print(
              '❌ Failed to update cart from booking provider: ${failure.message}');
        },
        (success) {
          ref.invalidate(fetchCartProvider);
          setState(() {
            _note = bookingData.notes;
          });
        },
      );
    } catch (e) {
      print('❌ Error updating cart from booking provider: $e');
    }
  }

  void _handleBookTask(BuildContext context, WidgetRef ref, Cart? cart) async {
    if (cart == null) return;

    try {
      isLoading.value = true;
      await ref.read(taskServiceProvider).bookTaskFromCart(
            context: context,
            payNow: _payNow,
            useWallet: _useWallet,
          );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      isLoading.value = false;
    }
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
    required this.currentNote,
    required this.onNoteUpdated,
  });

  final bool hasNote;
  final String? currentNote;
  final Function(String?) onNoteUpdated;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) => AddNoteModelSheet(
            isUpdate: hasNote,
            onNoteSaved: onNoteUpdated,
          ),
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
                          currentNote ?? '',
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

class BookTaskNewPaymentButton extends ConsumerStatefulWidget {
  const BookTaskNewPaymentButton(
      {super.key,
      required this.bookingData,
      required this.isLoadingNotifier,
      required this.handleBookTask,
      this.isPackageServiceBooking = false,
      this.isPurePackage = false,
      required this.payNow,
      required this.useWallet,
      required this.onPayNowChanged,
      required this.onUseWalletChanged});
  final BookingData bookingData;
  final ValueNotifier<bool> isLoadingNotifier;
  final Function()? handleBookTask;
  final bool isPackageServiceBooking;
  final bool isPurePackage;
  final bool payNow;
  final bool useWallet;
  final Function(bool) onPayNowChanged;
  final Function(bool) onUseWalletChanged;

  @override
  ConsumerState<BookTaskNewPaymentButton> createState() =>
      _BookTaskNewPaymentButtonState();
}

class _BookTaskNewPaymentButtonState
    extends ConsumerState<BookTaskNewPaymentButton> {
  bool _isPaymentOptionsExpanded = false;
  String? _selectedPaymentMethod = "Pay online";
  bool _useWallet = false;

  @override
  void initState() {
    super.initState();
    _useWallet = widget.useWallet;
    // For package bookings, always default to "Pay online"
    if (widget.isPackageServiceBooking) {
      _selectedPaymentMethod = "Pay online";
    } else {
      _selectedPaymentMethod = widget.payNow ? "Pay online" : "Pay on arrival";
    }
  }

  String _getCartPrice() {
    final cartAsync = ref.read(fetchCartProvider);
    final cart = cartAsync.when(
      data: (data) => data.cart,
      loading: () => null,
      error: (error, stack) => null,
    );

    if (cart?.pricingSummary?.toPay != null) {
      return cart!.pricingSummary!.toPay!.toStringAsFixed(0);
    }
    return '0';
  }

  bool _hasPricingItems() {
    final cartAsync = ref.read(fetchCartProvider);
    final cart = cartAsync.when(
      data: (data) => data.cart,
      loading: () => null,
      error: (error, stack) => null,
    );

    // Check if pricing breakdown has items
    if (cart?.pricingSummary?.items != null && cart!.pricingSummary!.items!.isNotEmpty) {
      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final hasPricingItems = _hasPricingItems();
    
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          top: -16,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              height: 8,
              width: 48,
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  color: Color(0xffEBEBEB)),
            ),
          ),
        ),
        verticalSpaceSmall,
        Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
                topRight: Radius.circular(16), topLeft: Radius.circular(16)),
            boxShadow: [
              BoxShadow(
                color: AppColors.secondary,
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              // Only show payment options if pricing breakdown has items
              if (_isPaymentOptionsExpanded && hasPricingItems) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    children: [
                      verticalSpaceMedium,
                      _buildPaymentOption(
                        path: SvgPaths.creditCard,
                        title: "Pay online",
                        isSelected: _selectedPaymentMethod == "Pay online",
                      ),
                      if (!widget.isPackageServiceBooking) ...[
                        verticalSpaceRegular,
                        _buildPaymentOption(
                          path: SvgPaths.payments,
                          title: "Pay on arrival",
                          isSelected:
                              _selectedPaymentMethod == "Pay on arrival",
                        ),
                      ],
                      verticalSpaceRegular,
                      Consumer(
                        builder: (context, ref, child) {
                          final walletBalanceAsync =
                              ref.watch(walletBalanceProvider);
                          return walletBalanceAsync.when(
                            data: (wallet) {
                              final walletBalance = wallet.balance ?? 0.0;
                              if (walletBalance <= 0) {
                                return const SizedBox.shrink();
                              }
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                    vertical: 8, horizontal: 8),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xffFFBB00),
                                      Color(0xffFF9800)
                                    ],
                                    begin: Alignment.centerLeft,
                                    end: Alignment.centerRight,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    CustomCheckbox(
                                      size: 18,
                                      activeBorderColor: Colors.white,
                                      inactiveBorderColor: Colors.white,
                                      activeColor: Colors.transparent,
                                      inactiveColor: Colors.transparent,
                                      value: _useWallet,
                                      onChanged: (value) {
                                        setState(() {
                                          _useWallet = value ?? false;
                                        });
                                        widget.onUseWalletChanged(_useWallet);
                                      },
                                    ),
                                    horizontalSpaceSmall,
                                    Text(
                                      "Use your wallet balance of ₹${walletBalance.toStringAsFixed(0)}",
                                      style: appTextTheme.labelMedium
                                          ?.copyWith(color: Colors.white),
                                    )
                                  ],
                                ),
                              );
                            },
                            loading: () => const SizedBox.shrink(),
                            error: (error, stack) => const SizedBox.shrink(),
                          );
                        },
                      )
                    ],
                  ),
                ),
                verticalSpaceMedium,
                const Divider(
                  height: 1,
                  color: Color(0xffCACACA),
                ),
              ],
              // Main payment section
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24),
                child: Row(
                  children: [
                    // Payment method selector - only show if pricing breakdown has items
                    if (hasPricingItems) ...[
                      Expanded(
                        child: InkWell(
                          onTap: () {
                            setState(() {
                              _isPaymentOptionsExpanded =
                                  !_isPaymentOptionsExpanded;
                            });
                          },
                          child: Row(
                            children: [
                              const Icon(
                                Icons.payment,
                                color: AppColors.orangeColor,
                                size: 28,
                              ),
                              horizontalSpaceSmall,
                              Text(
                                _selectedPaymentMethod ?? "Pay online",
                                style: appTextTheme.labelMedium?.copyWith(
                                  color: AppColors.secondary,
                                ),
                              ),
                              horizontalSpaceTiny,
                              Icon(
                                _isPaymentOptionsExpanded
                                    ? Icons.keyboard_arrow_up
                                    : Icons.keyboard_arrow_down,
                                color: const Color(0xffD9D9D9),
                                size: 16,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ] else
                      const Expanded(child: SizedBox()),
                    // Pay/Book button
                    ValueListenableBuilder<bool>(
                      valueListenable: widget.isLoadingNotifier,
                      builder: (context, isLoading, _) {
                        final cartAsync = ref.watch(fetchCartProvider);
                        
                        // Check required fields based on booking type
                        bool hasRequiredFields = false;
                        
                        if (widget.isPurePackage) {
                          // Pure Package: No requirements - always enable if not loading
                          hasRequiredFields = true;
                        } else if (widget.isPackageServiceBooking) {
                          // Package Service Booking: Require name, phone, address, scheduleSlot
                          final cart = cartAsync.maybeWhen(
                            data: (data) => data.cart,
                            orElse: () => null,
                          );
                          final hasScheduleSlot = cart?.scheduleSlot != null;
                          
                          hasRequiredFields = widget.bookingData.name != null &&
                              widget.bookingData.name!.isNotEmpty &&
                              widget.bookingData.phoneNumber != null &&
                              widget.bookingData.phoneNumber!.isNotEmpty &&
                              widget.bookingData.address != null &&
                              hasScheduleSlot;
                        } else {
                          // Pure Service Booking: Require name, phone, address, scheduleSlot (note and coupon optional)
                          final cart = cartAsync.maybeWhen(
                            data: (data) => data.cart,
                            orElse: () => null,
                          );
                          final hasScheduleSlot = cart?.scheduleSlot != null;
                          
                          hasRequiredFields = widget.bookingData.name != null &&
                              widget.bookingData.name!.isNotEmpty &&
                              widget.bookingData.phoneNumber != null &&
                              widget.bookingData.phoneNumber!.isNotEmpty &&
                              widget.bookingData.address != null &&
                              hasScheduleSlot;
                        }

                        final isButtonEnabled = !isLoading && hasRequiredFields;

                        // Show "Book task" for package service bookings or when no pricing items
                        final buttonText = (widget.isPackageServiceBooking || !hasPricingItems)
                            ? "Book task"
                            : (_selectedPaymentMethod == "Pay on arrival"
                                ? "Book task"
                                : "Pay ₹${_getCartPrice()}");

                        return ElevatedButton(
                          onPressed:
                              isButtonEnabled ? widget.handleBookTask : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isButtonEnabled
                                ? AppColors.primary
                                : Colors.grey,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 40, vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            elevation: 0,
                          ),
                          child: isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2.0,
                                    ),
                                  ),
                                )
                              : Text(
                                  buttonText,
                                  style: appTextTheme.bodyMedium?.copyWith(
                                    color: Colors.white,
                                  ),
                                ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentOption({
    required String title,
    required String path,
    bool isSelected = false,
  }) {
    return InkWell(
      onTap: () {
        setState(() {
          _selectedPaymentMethod = title;
          _isPaymentOptionsExpanded = false;
          // Update parent state
          widget.onPayNowChanged(title == "Pay online");
        });
      },
      child: Row(
        children: [
          SvgPicture.asset(
            path,
            height: 16,
            width: 16,
          ),
          horizontalSpaceSmall,
          Expanded(
            child: Text(
              title,
              style: appTextTheme.labelMedium?.copyWith(
                color: AppColors.secondary,
              ),
            ),
          ),
          const Icon(
            Icons.arrow_forward_ios_rounded,
            color: Color(0xffD9D9D9),
            size: 16,
          ),
        ],
      ),
    );
  }
}

class CouponWidgetCart extends ConsumerStatefulWidget {
  final CartResponseModel cart;

  const CouponWidgetCart({
    super.key,
    required this.cart,
  });

  @override
  ConsumerState<CouponWidgetCart> createState() => _CouponWidgetCartState();
}

class _CouponWidgetCartState extends ConsumerState<CouponWidgetCart> {
  Future<void> _showRemoveCouponDialog(String couponCode) async {
    await DeleteConfirmationDialog.showCouponRemove(
      context,
      couponCode: couponCode,
    );
  }

  @override
  Widget build(BuildContext context) {
    final couponsAsync = ref.watch(couponsProvider);

    // Get the applied coupon from the new cart system
    final appliedCoupon = widget.cart.cart?.couponCode?.trim();
    final couponDiscount = widget.cart.cart?.pricingSummary?.totalCouponDiscountAvailed ?? 0.0;
    final hasCoupon = (appliedCoupon != null && 
                       appliedCoupon.isNotEmpty && 
                       couponDiscount > 0);

    // Handle coupon loading errors gracefully
    return couponsAsync.when(
      data: (couponResponse) => _buildCouponWidget(
          context, ref, hasCoupon ? appliedCoupon : null, hasCoupon, couponsAsync),
      loading: () => _buildCouponWidget(
          context, ref, hasCoupon ? appliedCoupon : null, hasCoupon, couponsAsync),
      error: (error, __) => _buildCouponWidget(
          context, ref, hasCoupon ? appliedCoupon : null, hasCoupon, couponsAsync),
    );
  }

  Widget _buildCouponWidget(BuildContext context, WidgetRef ref,
      String? appliedCoupon, bool hasCoupon, AsyncValue couponsAsync) {
    return InkWell(
      onTap: () async {
        await showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) => const CouponModalSheet(),
        );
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
              padding: const EdgeInsets.all(10),
              decoration: const BoxDecoration(
                color: Color(0xffE5E5E5),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.percent,
                size: 21,
                color: AppColors.secondary,
              ),
            ),
            horizontalSpaceSmall,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (hasCoupon) ...[
                    Text(
                      "Applied: $appliedCoupon",
                      style: appTextTheme.titleSmall?.copyWith(
                        fontSize: kIsWeb ? 16 : 16.sp,
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      "Tap to change coupon",
                      style: appTextTheme.bodySmall?.copyWith(
                        color: AppColors.secondary,
                      ),
                    ),
                  ] else ...[
                    Text(
                      "Apply coupons & offers",
                      style: appTextTheme.titleSmall
                          ?.copyWith(fontSize: kIsWeb ? 18 : 18.sp, color: AppColors.secondary),
                    ),
                  ],
                ],
              ),
            ),
            if (!hasCoupon) // Only show offer count when no coupon is applied
              couponsAsync.when(
                data: (couponResponse) {
                  final count = couponResponse.count;
                  if (count > 0) {
                    return Text(
                      count == 1 ? "1 offer" : "$count offers",
                      style: appTextTheme.titleSmall,
                    );
                  }
                  return const SizedBox.shrink(); // Hide when count is 0
                },
                loading: () => const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor:
                        AlwaysStoppedAnimation<Color>(AppColors.primary),
                  ),
                ),
                error: (error, __) => Text(
                  "Error loading coupons",
                  style: appTextTheme.bodySmall?.copyWith(
                    color: Colors.red,
                    fontSize: kIsWeb ? 12 : 12.sp,
                  ),
                ),
              )
            else
              // Show remove button when coupon is applied
              InkWell(
                onTap: () {
                  _showRemoveCouponDialog(appliedCoupon ?? '');
                },
                child: const Icon(
                  Icons.delete_outline,
                  color: AppColors.secondary,
                  size: 20,
                ),
              ),
            const Icon(
              Icons.keyboard_arrow_right,
              color: AppColors.primary,
            ),
          ],
        ),
      ),
    );
  }
}
