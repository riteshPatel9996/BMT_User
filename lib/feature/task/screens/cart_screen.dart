// import 'package:auto_route/auto_route.dart';
// import 'package:bookmytask/core/constants/prefs_keys.dart';
// import 'package:bookmytask/core/provider/is_loading_provider.dart';
// import 'package:bookmytask/core/provider/shared_prefs_provider.dart';
// import 'package:bookmytask/core/theme/text_theme.dart';
// import 'package:bookmytask/core/utility/design_utility.dart';
// import 'package:bookmytask/core/widgets/common_model_sheet.dart';
// import 'package:bookmytask/feature/cart/addons/addon_screen.dart';
// import 'package:bookmytask/feature/cart/addons/model/addon_model.dart';
// import 'package:bookmytask/feature/cart/addons/provider/addon_provider.dart';
// import 'package:bookmytask/feature/cart/sub_screen/empty_cart_screen.dart';
// import 'package:bookmytask/feature/profile/repository/profile_repository.dart';
// import 'package:bookmytask/feature/service/screens/web_service_booking_page.dart';
// import 'package:bookmytask/feature/task/models/booking_data.dart';
// import 'package:bookmytask/feature/task/models/service_model.dart';
// import 'package:bookmytask/feature/task/models/service_price_breakdown.dart';
// import 'package:bookmytask/feature/task/models/cart_item.dart';
// import 'package:bookmytask/feature/task/providers/cart_provider.dart';
// import 'package:bookmytask/feature/task/service/task_service.dart';
// import 'package:bookmytask/feature/task/widgets/add_note_modelsheet_widget.dart';
// import 'package:bookmytask/feature/task/widgets/booking_confimation_section.dart';
// import 'package:bookmytask/feature/task/widgets/cancellation_policy_widget.dart';
// import 'package:bookmytask/feature/task/widgets/club_card_task.dart';
// import 'package:bookmytask/feature/user/model/address_model.dart';
// import 'package:bookmytask/feature/user/model/user_model_api.dart';
// import 'package:bookmytask/feature/user/repository/user_repository.dart';
// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:responsive_framework/responsive_framework.dart';
// import '../../../core/constants/paths.dart';
// import '../../../core/router/app_router.gr.dart';
// import '../../../core/theme/app_colors.dart';
// import '../../../core/widgets/custom_checkbox.dart';
// import '../../../core/widgets/loader.dart';
// import '../../../core/widgets/symmetric_padding.dart';
// import '../../home/widgets/task_card.dart';
// import '../widgets/billing_section_widget.dart';
// import '../widgets/cart_widget/service_agrement.dart';
// import '../widgets/selected_addons_display.dart';
// import '../widgets/coupon_modal_sheet_widget.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import '../providers/booking_notifier.dart';
// import '../providers/coupon_provider.dart';
// import 'package:bookmytask/feature/bmt_club/provider/user_details_provider.dart';
// import 'package:bookmytask/feature/profile/provider/fetch_wallet_balance_provider.dart';
// import 'package:flutter_svg/flutter_svg.dart';
//
// class CartPage extends ConsumerStatefulWidget {
//   const CartPage({
//     super.key,});
//
//   @override
//   ConsumerState<CartPage> createState() => _YourTaskListState();
// }
//
// class _YourTaskListState extends ConsumerState<CartPage> {
//   final ValueNotifier<bool> _isLoadingNotifier = ValueNotifier<bool>(false);
//   bool _payNow = true;
//   bool _useWallet = false; // Add new state for wallet usage
//   String? _selectedPaymentMethod = "Pay online";
//
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _initializeBookingData();
//     });
//   }
//
//   Future<void> updatePersonalInfo() async {
//     final userId = ref.read(prefsProvider).getString(PrefKeys.userId);
//     if (userId != null) {
//       final userDetails =
//           await ref.read(userRepositoryProvider).fetchUserDetails(userId);
//       final addressDetails =
//           await ref.read(profileRepositoryProvider).fetchAddress(userId);
//       if (addressDetails.isRight()) {
//         ref.read(bookingProvider.notifier).updateAddress(
//             addressDetails.fold((l) => AddressModel(), (r) => r[0]));
//       }
//       if (userDetails.isRight()) {
//         ref.read(bookingProvider.notifier).updateNameAndPhoneNumber(
//             userDetails.fold((l) => '', (r) => r.name ?? ''),
//             userDetails.fold((l) => '', (r) => r.phoneNumber ?? ''));
//       }
//     }
//   }
//
//   Future<void> _initializeBookingData() async {
//     ref.read(isLoadingProvider.notifier).state = true;
//     ref.read(bookingProvider.notifier).reset();
//
//     // Load cart items - since cart only allows one category, get all items
//     final cartItems = ref.read(cartProvider);
//
//     if (cartItems.isEmpty) {
//       ref.read(isLoadingProvider.notifier).state = false;
//       return;
//     }
//
//     // Add all addons from cart items to booking provider
//     for (final cartItem in cartItems) {
//       for (final addon in cartItem.addons) {
//         ref.read(bookingProvider.notifier).toggleAddon(addon);
//       }
//     }
//
//     await updatePersonalInfo();
//     await updatePriceBreakdown();
//     ref.read(isLoadingProvider.notifier).state = false;
//   }
//
//   Future<void> updatePriceBreakdown() async {
//     final cartItems = ref.read(cartProvider);
//     if (cartItems.isEmpty) return;
//
//     // Get categoryId from the first cart item
//     final categoryId = cartItems.first.categoryId;
//
//     // Get current coupon code from cart items
//     final currentCouponCode =
//         cartItems.isNotEmpty ? cartItems.first.couponCode : null;
//
//     await ref.read(taskServiceProvider).updateMultiServicePriceBreakdown(
//           categoryId: categoryId,
//           couponCode: currentCouponCode,
//         );
//   }
//
//   Future<void> _handleBookTask() async {
//     if (_isLoadingNotifier.value) return;
//
//     _isLoadingNotifier.value = true;
//
//     // Get cart items
//     final cartItems = ref.read(cartProvider);
//
//     if (cartItems.isEmpty) {
//       _isLoadingNotifier.value = false;
//       return;
//     }
//
//     final firstItem = cartItems.first;
//
//     // Check if this is a package booking
//     final isPackageBooking =
//         firstItem.isPackageServiceBooking || firstItem.packageId != null;
//
//     // Update payment logic based on selected payment method
//     final payNow = _selectedPaymentMethod == "Pay online";
//     final useWallet = _useWallet && payNow; // Only use wallet for online payments
//
//
//
//     await ref.read(taskServiceProvider).bookTask(
//         categoryId: firstItem.categoryId,
//         serviceId: firstItem.service.id,
//         optionId: firstItem.questionOptionId,
//         isFromPackage: isPackageBooking, // Set based on package detection
//         packageId: firstItem.packageId,
//         packageBookingId: firstItem.packageBookingId,
//         context: context,
//         payNow: payNow,
//         useWallet: useWallet);
//     _isLoadingNotifier.value = false;
//   }
//
//   @override
//   void dispose() {
//     _isLoadingNotifier.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final bookingData = ref.watch(bookingProvider);
//     final breakdownPrice = bookingData.priceBreakdown;
//     final hasNote = bookingData.notes != null && bookingData.notes!.isNotEmpty;
//     final userDetails = ref.watch(userDetailsProvider);
//     final isLoading = ref.watch(isLoadingProvider) || userDetails.isLoading;
//     final isDesktop = ResponsiveBreakpoints.of(context).largerThan(TABLET);
//     final userData = userDetails.value;
//     // Get cart items
//     final cartItems = ref.watch(cartProvider);
//
//     // Check if this is a package booking
//     final isPackageBooking = cartItems
//         .any((item) => item.isPackageServiceBooking || item.packageId != null);
//
//     if (cartItems.isEmpty) {
//       return const EmptyCartScreen();
//     }
//
//     // Get categoryId from the first cart item
//     final categoryId = cartItems.first.categoryId;
//
//     return Scaffold(
//       body: SafeArea(
//         bottom: false,
//         child: isDesktop
//             ? WebCartPage(
//                 canEditAddons: true,
//                 isLoading: isLoading,
//                 service: cartItems.isNotEmpty
//                     ? cartItems.first.service
//                     : ServiceModel(),
//                 categoryId: categoryId,
//                 isFromPackage: isPackageBooking,
//                 optionId: cartItems.isNotEmpty ? cartItems.first.questionOptionId : null,
//                 packageId: cartItems.isNotEmpty ? cartItems.first.packageId : null,
//                 packageBookingId: cartItems.isNotEmpty ? cartItems.first.packageBookingId : null,
//                 isPackageServiceBooking: isPackageBooking,
//                 userData: userData ?? UserDetailsModel(),
//               )
//             : isLoading
//                 ? const Center(child: CommonScreenNavLoader())
//                 : (cartItems.isEmpty)
//                     ? Column(
//                         children: [
//                           header(context),
//                           Container(
//                             width: 200,
//                             height: 200,
//                             decoration: BoxDecoration(
//                               color: Colors.grey[50],
//                               borderRadius: BorderRadius.circular(100),
//                             ),
//                             child: Icon(
//                               Icons.shopping_cart_outlined,
//                               size: 80,
//                               color: Colors.grey[400],
//                             ),
//                           ),
//                           verticalSpaceLarge,
//                           Text(
//                             "Your cart is empty",
//                             style: appTextTheme.headlineMedium?.copyWith(
//                               color: AppColors.primary,
//                               fontWeight: FontWeight.w600,
//                             ),
//                             textAlign: TextAlign.center,
//                           ),
//                           verticalSpaceSmall,
//
//                           // Subtitle message
//                           Text(
//                             "Looks like you haven't added any services yet.\nStart exploring and add your first service to get started!",
//                             style: appTextTheme.bodyMedium?.copyWith(
//                               color: Colors.grey[600],
//                               height: 1.5,
//                             ),
//                             textAlign: TextAlign.center,
//                           ),
//                         ],
//                       )
//                     : Column(
//                         children: [
//                           Expanded(
//                             child: ScrollConfiguration(
//                               behavior: ScrollConfiguration.of(context)
//                                   .copyWith(overscroll: false),
//                               child: SingleChildScrollView(
//                                 physics: const ClampingScrollPhysics(),
//                                 child: SymmetricPadding(
//                                   vertical: 22,
//                                   child: Column(
//                                     crossAxisAlignment:
//                                         CrossAxisAlignment.start,
//                                     children: [
//                                       header(context),
//                                       verticalSpaceRegular,
//                                       // Display multiple cart items in a single card
//                                       Container(
//                                         padding: const EdgeInsets.all(16),
//                                         decoration: BoxDecoration(
//                                           color: const Color(0XFFF2F2F2),
//                                           borderRadius:
//                                               BorderRadius.circular(12),
//                                         ),
//                                         child: Column(
//                                           children: [
//                                             ...cartItems
//                                                 .asMap()
//                                                 .entries
//                                                 .map((entry) {
//                                               final index = entry.key;
//                                               final cartItem = entry.value;
//                                               final isLast =
//                                                   index == cartItems.length - 1;
//
//                                               return Column(
//                                                 children: [
//                                                   TaskDetailsListtile(
//                                                     service: cartItem.service,
//                                                     canEditAddons: true,
//                                                     categoryId: categoryId,
//                                                     cartItem: cartItem,
//                                                     onRemove: () {
//                                                       // Remove the service from cart
//                                                       ref
//                                                           .read(cartProvider
//                                                               .notifier)
//                                                           .removeFromCart(
//                                                               cartItem);
//                                                       // Update price breakdown
//                                                       final currentCartItems =
//                                                           ref.read(
//                                                               cartProvider);
//                                                       ref
//                                                           .read(
//                                                               taskServiceProvider)
//                                                           .updateMultiServicePriceBreakdown(
//                                                             categoryId:
//                                                                 categoryId,
//                                                             couponCode: currentCartItems
//                                                                     .isNotEmpty
//                                                                 ? currentCartItems
//                                                                     .first
//                                                                     .couponCode
//                                                                 : null,
//                                                           );
//                                                     },
//                                                   ),
//                                                   if (!isLast) ...[
//                                                     const Divider(
//                                                       height: 1,
//                                                       thickness: 1,
//                                                       color: Color(0xFFE0E0E0),
//                                                     ),
//                                                     verticalSpaceSmall,
//                                                   ],
//                                                 ],
//                                               );
//                                             }).toList(),
//                                             // Add the note at the end of all services
//                                             Text(
//                                               "Please note: Your booking includes 1 hour of service. If the task requires more time, our taskman will inform you in advance, and you can settle any additional charges at that point.",
//                                               style: appTextTheme.headlineSmall
//                                                   ?.copyWith(
//                                                       color:
//                                                           AppColors.secondary),
//                                             ),
//                                           ],
//                                         ),
//                                       ),
//                                       verticalSpaceMedium,
//                                       // Only show ClubCardTask if user doesn't have membership
//                                       if (userData?.membership == null) ...[
//                                         const ClubCardTask(),
//                                         verticalSpaceRegular,
//                                       ],
//
//                                       // Only show note widget for non-package bookings
//                                       if (!isPackageBooking) ...[
//                                         NoteTakeWidget(
//                                           hasNote: hasNote,
//                                           bookingData: bookingData,
//                                         ),
//                                         verticalSpaceRegular,
//                                       ],
//
//                                       Text(
//                                         "Tasks often booked together",
//                                         style: appTextTheme.bodyMedium
//                                             ?.copyWith(
//                                                 fontSize: 20,
//                                                 color: AppColors.primary),
//                                       ),
//                                       verticalSpaceRegular,
//                                       const otherServicesList(),
//                                       verticalSpaceRegular,
//                                       CouponWidgetCart(),
//                                       // Only show booking confirmation section for non-package bookings
//                                       if (!isPackageBooking) ...[
//                                         const BookingConfirmationSection(),
//                                       ],
//                                       verticalSpaceMedium,
//                                       const ServiceAgreementList(
//                                       ),
//                                       verticalSpaceRegular,
//
//                                       const Divider(
//                                         color: AppColors.secondary,
//                                       ),
//                                       verticalSpaceRegular,
//                                       const CancellationPolicyWidget(),
//                                       verticalSpaceRegular,
//                                       BillingSection(
//                                         breakDownPrice:
//                                             breakdownPrice ?? BreakDownPrice(),
//                                       ),
//                                       verticalSpaceRegular,
//                                     ],
//                                   ),
//                                 ),
//                               ),
//                             ),
//                           ),
//                           BookTaskNewPaymentButton(
//                             bookingData: bookingData,
//                             isLoadingNotifier: _isLoadingNotifier,
//                             handleBookTask: _handleBookTask,
//                             isPackageServiceBooking: isPackageBooking,
//                             payNow: _payNow,
//                             useWallet: _useWallet,
//                             onPayNowChanged: (value) {
//                               setState(() {
//                                 _payNow = value;
//                                 _selectedPaymentMethod = value ? "Pay online" : "Pay on arrival";
//                                 // Reset wallet usage when switching to Pay Later
//                                 if (!value) {
//                                   _useWallet = false;
//                                 }
//                               });
//                             },
//                             onUseWalletChanged: (value) {
//                               // Add new callback
//                               setState(() {
//                                 _useWallet = value;
//                               });
//                             },
//                           ),
//                         ],
//                       ),
//       ),
//     );
//   }
//
//   Widget header(BuildContext context) {
//     return Row(
//       children: [
//         InkWell(
//             onTap: () {
//               if (mounted) {
//                 Navigator.pop(context);
//               }
//             },
//             child: const Icon(
//               Icons.keyboard_arrow_left,
//               color: AppColors.secondary,
//             )),
//         horizontalSpaceTiny,
//         Text(
//           "Your task list",
//           style: appTextTheme.titleSmall,
//         ),
//         const Spacer(),
//         InkWell(
//           onTap: () {
//             // Check if the widget is still mounted before navigating
//             if (mounted) {
//               context.router.push(BottomNavBarRoute(currentIndex: 2));
//             }
//           },
//           child: const Icon(
//             Icons.person_outline_outlined,
//             color: Color.fromARGB(255, 0, 0, 0),
//           ),
//         )
//       ],
//     );
//   }
// }
//
// class otherServicesList extends StatelessWidget {
//   const otherServicesList({
//     super.key,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return SizedBox(
//       height: 230,
//       child: ListView.builder(
//         physics: const BouncingScrollPhysics(),
//         scrollDirection: Axis.horizontal,
//         itemCount: 10,
//         itemBuilder: (context, index) {
//           return const Padding(
//             padding: EdgeInsets.only(right: 16.0),
//             child: SizedBox(
//               width: 160,
//               child: TaskCard(
//                 isMobile: true,
//                 isDiscounted: false,
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }
// }
//
// class NoteTakeWidget extends StatelessWidget {
//   const NoteTakeWidget({
//     super.key,
//     required this.hasNote,
//     required this.bookingData,
//   });
//
//   final bool hasNote;
//   final BookingData bookingData;
//
//   @override
//   Widget build(BuildContext context) {
//     return InkWell(
//       onTap: () {
//         showModalBottomSheet(
//           context: context,
//           isScrollControlled: true,
//           backgroundColor: Colors.transparent,
//           builder: (context) => AddNoteModelSheet(isUpdate: hasNote),
//         );
//       },
//       child: Container(
//         padding: const EdgeInsets.all(16),
//         decoration: BoxDecoration(
//           color: const Color(0xffF2F2F2),
//           borderRadius: BorderRadius.circular(10),
//         ),
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.start,
//           children: [
//             Container(
//               padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//               decoration: const BoxDecoration(
//                 color: Color(0xffD9D9D9),
//                 shape: BoxShape.circle,
//               ),
//               child: const Icon(
//                 Icons.edit_outlined,
//                 color: AppColors.secondary,
//               ),
//             ),
//             horizontalSpaceSmall,
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   hasNote
//                       ? Text(
//                           bookingData.notes ?? '',
//                           style: appTextTheme.titleSmall?.copyWith(),
//                         )
//                       : const SizedBox.shrink(),
//                   Text(
//                     hasNote
//                         ? "Update note for the Service Executive"
//                         : "Add a note for the Service Executive",
//                     style: appTextTheme.titleSmall
//                         ?.copyWith(color: AppColors.secondary),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// class TaskDetailsListtile extends ConsumerWidget {
//   const TaskDetailsListtile(
//       {required this.service,
//       this.canEditAddons = true,
//       required this.categoryId,
//       required this.cartItem,
//       super.key,
//       this.onRemove});
//   final ServiceModel? service;
//   final bool canEditAddons;
//   final int categoryId;
//   final CartItem cartItem;
//   final Function()? onRemove;
//
//   double _getServicePriceFromBreakdown(
//       BookingData bookingData, ServiceModel? service) {
//     if (bookingData.priceBreakdown?.items == null || service?.id == null) {
//       return (service?.price ?? 0).toDouble();
//     }
//
//     // Find the item in pricing breakdown that matches this service
//     for (final item in bookingData.priceBreakdown!.items!) {
//       if (item.referenceId == service!.id && item.type == "service") {
//         return (item.amount ?? 0).toDouble();
//       }
//     }
//
//     // Fallback to service price if not found in breakdown
//     return (service?.price ?? 0).toDouble();
//   }
//
//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
//     final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
//     final bookingData = ref.watch(bookingProvider);
//
//     // Check if service has addons available
//     final addonsAsync = ref.watch(addOnsProvider(service?.id ?? 0));
//     final hasAddonsAvailable = addonsAsync.when(
//       data: (addons) => addons.isNotEmpty,
//       loading: () => false,
//       error: (_, __) => false,
//     );
//
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Icon(
//               Icons.electrical_services_rounded,
//               color: Color(0xffD9D9D9),
//             ),
//             horizontalSpaceSmall,
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     maxLines: 3,
//                     overflow: TextOverflow.visible,
//                     service?.name ?? 'Electrical Service',
//                     style: appTextTheme.titleSmall
//                         ?.copyWith(color: AppColors.primary, fontSize: 18),
//                   ),
//                   verticalSpaceTiny,
//                   Row(
//                     children: [
//                       Text(
//                         service?.type ?? 'Inspection visit',
//                         style: appTextTheme.headlineSmall?.copyWith(
//                           fontSize: isMobile ? 14 : 16,
//                           color: const Color(0xFF6A6A6A),
//                         ),
//                       ),
//                       Text(
//                         '  |  ',
//                         style: appTextTheme.headlineSmall?.copyWith(
//                           fontSize: isMobile ? 14 : 16,
//                           color: const Color(0xFF6A6A6A),
//                         ),
//                       ),
//                       Text(
//                         '${service?.avgDurationBookingDetails ?? 1} hour',
//                         style: appTextTheme.headlineSmall?.copyWith(
//                           fontSize: isMobile ? 14 : 16,
//                           color: const Color(0xFF6A6A6A),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//             Row(
//               children: [
//                 Text(
//                   _getServicePriceFromBreakdown(bookingData, service) > 0
//                       ? '₹${_getServicePriceFromBreakdown(bookingData, service).toInt()}'
//                       : '',
//                   style: appTextTheme.headlineSmall
//                       ?.copyWith(color: AppColors.secondary, fontSize: 18),
//                 ),
//                 if (onRemove != null) ...[
//                   horizontalSpaceSmall,
//                   InkWell(
//                     onTap: onRemove,
//                     child: const Icon(
//                       Icons.delete_outline,
//                       color: AppColors.secondary,
//                       size: 20,
//                     ),
//                   ),
//                 ],
//               ],
//             ),
//           ],
//         ),
//         isMobile ? verticalSpaceTiny : verticalSpaceSmall,
//         canEditAddons && hasAddonsAvailable
//             ? Row(
//                 children: [
//                   const Icon(
//                     Icons.electrical_services_rounded,
//                     color: Colors.transparent,
//                   ),
//                   horizontalSpaceSmall,
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         SelectedAddonsDisplay(
//                           showTitle: true,
//                           title: "Selected Add-ons",
//                           showPrice: true,
//                           addons: cartItem
//                               .addons, // Pass the specific addons for this service
//                         ),
//                         InkWell(
//                           onTap: () async {
//                             // Get the current cart item's addons and selections
//                             final currentAddons = cartItem.addons;
//                             final currentAddonSelections =
//                                 cartItem.addonSelections;
//
//                             Map<String, dynamic>? result;
//                             if (kIsWeb) {
//                               result = await showDialog<Map<String, dynamic>>(
//                                 context: context,
//                                 builder: (context) => CommonWebModalSheet(
//                                   child: IntrinsicWidth(
//                                     child: IntrinsicHeight(
//                                       child: AddonScreenModelSheet(
//                                         service: service,
//                                         isYourTaskList: true,
//                                         currentAddons: currentAddons,
//                                         currentAddonSelections:
//                                             currentAddonSelections,
//                                         categoryId: categoryId,
//                                         packageId: cartItem.packageId,
//                                         packageBookingId:
//                                             cartItem.packageBookingId,
//                                         isPackageServiceBooking:
//                                             cartItem.isPackageServiceBooking,
//                                         optionId: cartItem.questionOptionId,
//                                       ),
//                                     ),
//                                   ),
//                                 ),
//                               );
//                             } else {
//                               result = await showModalBottomSheet<
//                                   Map<String, dynamic>>(
//                                 context: context,
//                                 isScrollControlled: true,
//                                 backgroundColor: Colors.transparent,
//                                 builder: (context) => AddonScreenModelSheet(
//                                   service: service,
//                                   isYourTaskList: true,
//                                   currentAddons: currentAddons,
//                                   currentAddonSelections:
//                                       currentAddonSelections,
//                                   categoryId: categoryId,
//                                   packageId: cartItem.packageId,
//                                   packageBookingId: cartItem.packageBookingId,
//                                   isPackageServiceBooking:
//                                       cartItem.isPackageServiceBooking,
//                                   optionId: cartItem.questionOptionId,
//                                 ),
//                               );
//                             }
//
//                             if (result != null) {
//                               // Update the cart item with new addons and selections
//                               final updatedAddons =
//                                   result['addons'] as List<AddOnModel>;
//                               final updatedSelections =
//                                   result['addonSelections']
//                                       as Map<int, dynamic>;
//                               final updatedCartItem = cartItem.copyWith(
//                                 addons: updatedAddons,
//                                 addonSelections: updatedSelections,
//                               );
//                               ref
//                                   .read(cartProvider.notifier)
//                                   .updateCartItem(updatedCartItem);
//
//                               // Update price breakdown
//                               final currentCartItems = ref.read(cartProvider);
//                               await ref
//                                   .read(taskServiceProvider)
//                                   .updateMultiServicePriceBreakdown(
//                                     categoryId: categoryId,
//                                     couponCode: currentCartItems.isNotEmpty
//                                         ? currentCartItems.first.couponCode
//                                         : null,
//                                   );
//                             }
//                           },
//                           child: Row(
//                             children: [
//                               Text(
//                                 'Edit Add-ons',
//                                 style: appTextTheme.titleSmall?.copyWith(
//                                   fontSize: isTablet ? 16 : 14,
//                                   color: AppColors.primary,
//                                 ),
//                               ),
//                               isMobile
//                                   ? horizontalSpaceTiny
//                                   : horizontalSpaceSmall,
//                               Icon(
//                                 Icons.arrow_forward_ios,
//                                 size: isMobile ? 16 : 12,
//                                 color: AppColors.primary,
//                               ),
//                             ],
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               )
//             : const SizedBox.shrink(),
//         isMobile ? verticalSpaceRegular : verticalSpaceMedium,
//       ],
//     );
//   }
// }
//
// class BookTaskNewPaymentButton extends ConsumerStatefulWidget {
//   const BookTaskNewPaymentButton(
//       {super.key,
//         required this.bookingData,
//         required this.isLoadingNotifier,
//         required this.handleBookTask,
//         this.isPackageServiceBooking = false,
//         required this.payNow,
//         required this.useWallet,
//         required this.onPayNowChanged,
//         required this.onUseWalletChanged});
//   final BookingData bookingData;
//   final ValueNotifier<bool> isLoadingNotifier;
//   final Function()? handleBookTask;
//   final bool isPackageServiceBooking;
//   final bool payNow;
//   final bool useWallet;
//   final Function(bool) onPayNowChanged;
//   final Function(bool) onUseWalletChanged;
//
//   @override
//   ConsumerState<BookTaskNewPaymentButton> createState() => _BookTaskNewPaymentButtonState();
// }
//
// class _BookTaskNewPaymentButtonState extends ConsumerState<BookTaskNewPaymentButton> {
//   bool _isPaymentOptionsExpanded = false;
//   String? _selectedPaymentMethod = "Pay online";
//   bool _useWallet = false;
//
//   @override
//   void initState() {
//     super.initState();
//     _useWallet = widget.useWallet;
//     // For package bookings, always default to "Pay online"
//     if (widget.isPackageServiceBooking) {
//       _selectedPaymentMethod = "Pay online";
//     } else {
//       _selectedPaymentMethod = widget.payNow ? "Pay online" : "Pay on arrival";
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Stack(
//       clipBehavior: Clip.none,
//       children: [
//         Positioned(
//           top: -16,
//           left: 0,
//           right: 0,
//           child: Center(
//             child: Container(
//               height: 8,
//               width: 48,
//               decoration: BoxDecoration(
//                   borderRadius: BorderRadius.circular(24),
//                   color: Color(0xffEBEBEB)),
//             ),
//           ),
//         ),
//         verticalSpaceSmall,
//         Container(
//           decoration: const BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.only(
//                 topRight: Radius.circular(16), topLeft: Radius.circular(16)),
//             boxShadow: [
//               BoxShadow(
//                 color: AppColors.secondary,
//                 blurRadius: 8,
//                 offset: Offset(0, 2),
//               ),
//             ],
//           ),
//           child: Column(
//             children: [
//               if (_isPaymentOptionsExpanded) ...[
//                 Padding(
//                   padding: const EdgeInsets.symmetric(horizontal: 16.0),
//                   child: Column(
//                     children: [
//                       verticalSpaceMedium,
//                       _buildPaymentOption(
//                         path: SvgPaths.creditCard,
//                         title: "Pay online",
//                         isSelected: _selectedPaymentMethod == "Pay online",
//                       ),
//                       if (!widget.isPackageServiceBooking) ...[
//                         verticalSpaceRegular,
//                         _buildPaymentOption(
//                           path: SvgPaths.payments,
//                           title: "Pay on arrival",
//                           isSelected: _selectedPaymentMethod == "Pay on arrival",
//                         ),
//                       ],
//                       verticalSpaceRegular,
//                       Consumer(
//                         builder: (context, ref, child) {
//                           final walletBalanceAsync =
//                           ref.watch(walletBalanceProvider);
//                           return walletBalanceAsync.when(
//                             data: (wallet) {
//                               final walletBalance = wallet.balance ?? 0.0;
//                               if (walletBalance <= 0) {
//                                 return const SizedBox.shrink();
//                               }
//                               return Container(
//                                 padding: const EdgeInsets.symmetric(
//                                     vertical: 8, horizontal: 8),
//                                 decoration: BoxDecoration(
//                                   borderRadius: BorderRadius.circular(8),
//                                   gradient: const LinearGradient(
//                                     colors: [
//                                       Color(0xffFFBB00),
//                                       Color(0xffFF9800)
//                                     ],
//                                     begin: Alignment.centerLeft,
//                                     end: Alignment.centerRight,
//                                   ),
//                                 ),
//                                 child: Row(
//                                   children: [
//                                     CustomCheckbox(
//                                       size: 18,
//                                       activeBorderColor: Colors.white,
//                                       inactiveBorderColor: Colors.white,
//                                       activeColor: Colors.transparent,
//                                       inactiveColor: Colors.transparent,
//                                       value: _useWallet,
//                                       onChanged: (value) {
//                                         setState(() {
//                                           _useWallet = value ?? false;
//                                         });
//                                         widget.onUseWalletChanged(_useWallet);
//                                       },
//                                     ),
//                                     horizontalSpaceSmall,
//                                     Text(
//                                       "Use your wallet balance of ₹${walletBalance.toStringAsFixed(0)}",
//                                       style: appTextTheme.labelMedium
//                                           ?.copyWith(color: Colors.white),
//                                     )
//                                   ],
//                                 ),
//                               );
//                             },
//                             loading: () => const SizedBox.shrink(),
//                             error: (error, stack) => const SizedBox.shrink(),
//                           );
//                         },
//                       )
//                     ],
//                   ),
//                 ),
//                 verticalSpaceMedium,
//                 const Divider(
//                   height: 1,
//                   color: Color(0xffCACACA),
//                 ),
//               ],
//               // Main payment section - only when there are pending payments
//                 Padding(
//                   padding: const EdgeInsets.symmetric(
//                       horizontal: 16.0, vertical: 24),
//                   child: Row(
//                     children: [
//                       Expanded(
//                         child: InkWell(
//                           onTap: () {
//                             setState(() {
//                               _isPaymentOptionsExpanded =
//                               !_isPaymentOptionsExpanded;
//                             });
//                           },
//                           child: Row(
//                             children: [
//                               const Icon(
//                                 Icons.payment,
//                                 color: AppColors.orangeColor,
//                                 size: 28,
//                               ),
//                               horizontalSpaceSmall,
//                               Text(
//                                 _selectedPaymentMethod ?? "Pay online",
//                                 style: appTextTheme.labelMedium?.copyWith(
//                                   color: AppColors.secondary,
//                                 ),
//                               ),
//                               horizontalSpaceTiny,
//                               Icon(
//                                 _isPaymentOptionsExpanded
//                                     ? Icons.keyboard_arrow_up
//                                     : Icons.keyboard_arrow_down,
//                                 color: const Color(0xffD9D9D9),
//                                 size: 16,
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//                       // Pay button
//                       ValueListenableBuilder<bool>(
//                         valueListenable: widget.isLoadingNotifier,
//                         builder: (context, isLoading, _) {
//                           final isSlotSelected = widget.bookingData.taskSchedule != null;
//                           // For package bookings, don't require slot selection
//                           final isButtonEnabled = !isLoading &&
//                               (widget.isPackageServiceBooking || isSlotSelected);
//
//                           return ElevatedButton(
//                             onPressed: isButtonEnabled ? widget.handleBookTask : null,
//                             style: ElevatedButton.styleFrom(
//                               backgroundColor: isButtonEnabled ? AppColors.primary : Colors.grey,
//                               padding: const EdgeInsets.symmetric(
//                                   horizontal: 40, vertical: 16),
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(8),
//                               ),
//                               elevation: 0,
//                             ),
//                             child: isLoading
//                                 ? const SizedBox(
//                               height: 20,
//                               width: 20,
//                               child: Center(
//                                 child: CircularProgressIndicator(
//                                   color: Colors.white,
//                                   strokeWidth: 2.0,
//                                 ),
//                               ),
//                             )
//                                 : Text(
//                               _selectedPaymentMethod == "Pay on arrival"
//                                   ? "Book task"
//                                   : "Pay ₹${widget.bookingData.priceBreakdown?.toPay ?? '0'}",
//                               style: appTextTheme.bodyMedium?.copyWith(
//                                 color: Colors.white,
//                               ),
//                             ),
//                           );
//                         },
//                       ),
//                     ],
//                   ),
//                 ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildPaymentOption({
//     required String title,
//     required String path,
//     bool isSelected = false,
//   }) {
//     return InkWell(
//       onTap: () {
//         setState(() {
//           _selectedPaymentMethod = title;
//           _isPaymentOptionsExpanded = false;
//           // Update parent state
//           widget.onPayNowChanged(title == "Pay online");
//         });
//       },
//       child: Row(
//         children: [
//           SvgPicture.asset(
//             path,
//             height: 16,
//             width: 16,
//           ),
//           horizontalSpaceSmall,
//           Expanded(
//             child: Text(
//               title,
//               style: appTextTheme.labelMedium?.copyWith(
//                 color: AppColors.secondary,
//               ),
//             ),
//           ),
//           const Icon(
//             Icons.arrow_forward_ios_rounded,
//             color: Color(0xffD9D9D9),
//             size: 16,
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// class CouponWidgetCart extends ConsumerWidget {
//   const CouponWidgetCart({super.key});
//
//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final couponsAsync = ref.watch(couponsProvider);
//     final cartItems = ref.watch(cartProvider);
//
//     // Get the applied coupon from cart items
//     final appliedCoupon =
//         cartItems.isNotEmpty ? cartItems.first.couponCode : null;
//     final hasCoupon = appliedCoupon != null && appliedCoupon.isNotEmpty;
//
//     return InkWell(
//       onTap: () async {
//         await showModalBottomSheet(
//           context: context,
//           isScrollControlled: true,
//           backgroundColor: Colors.transparent,
//           builder: (context) => const CouponModalSheet(),
//         );
//       },
//       child: Container(
//         padding: const EdgeInsets.all(16),
//         decoration: BoxDecoration(
//           color: const Color(0xffF2F2F2),
//           borderRadius: BorderRadius.circular(8),
//         ),
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.start,
//           children: [
//             Container(
//               padding: const EdgeInsets.all(10),
//               decoration: const BoxDecoration(
//                 color: Color(0xffE5E5E5),
//                 shape: BoxShape.circle,
//               ),
//               child: const Icon(
//                 Icons.percent,
//                 size: 21,
//                 color: AppColors.secondary,
//               ),
//             ),
//             horizontalSpaceSmall,
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   if (hasCoupon) ...[
//                     Text(
//                       "Applied: $appliedCoupon",
//                       style: appTextTheme.titleSmall?.copyWith(
//                         fontSize: 16,
//                         color: AppColors.primary,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                     Text(
//                       "Tap to change coupon",
//                       style: appTextTheme.bodySmall?.copyWith(
//                         color: AppColors.secondary,
//                       ),
//                     ),
//                   ] else ...[
//                     Text(
//                       "Apply coupons & offers",
//                       style: appTextTheme.titleSmall
//                           ?.copyWith(fontSize: 18, color: AppColors.secondary),
//                     ),
//                   ],
//                 ],
//               ),
//             ),
//             if (!hasCoupon) // Only show offer count when no coupon is applied
//               couponsAsync.when(
//                 data: (couponResponse) {
//                   final count = couponResponse.count;
//                   if (count > 0) {
//                     return Text(
//                       count == 1 ? "1 offer" : "$count offers",
//                       style: appTextTheme.titleSmall,
//                     );
//                   }
//                   return const SizedBox.shrink(); // Hide when count is 0
//                 },
//                 loading: () => const SizedBox(
//                   width: 16,
//                   height: 16,
//                   child: CircularProgressIndicator(
//                     strokeWidth: 2,
//                     valueColor:
//                         AlwaysStoppedAnimation<Color>(AppColors.primary),
//                   ),
//                 ),
//                 error: (_, __) => const SizedBox.shrink(), // Hide on error
//               )
//             else
//               const SizedBox.shrink(), // Placeholder when coupon is applied
//             const Icon(
//               Icons.keyboard_arrow_right,
//               color: AppColors.primary,
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
