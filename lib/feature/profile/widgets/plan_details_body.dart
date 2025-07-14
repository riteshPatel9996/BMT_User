// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:bookmytask/core/utility/app_utiles.dart';
// import 'package:bookmytask/feature/profile/shimmer/plan_detail_shimmer.dart';
// import 'package:bookmytask/feature/profile/widgets/booking_card.dart';
// import 'package:bookmytask/feature/profile/widgets/sub_widgets/progress_bar_indicator.dart';
// import 'package:bookmytask/core/theme/app_colors.dart';
// import 'package:bookmytask/core/theme/text_theme.dart';
// import 'package:bookmytask/core/utility/design_utility.dart';
// import 'package:bookmytask/core/widgets/symmetric_padding.dart';
// import 'package:bookmytask/feature/task/models/user_package.dart';
// import 'package:bookmytask/feature/profile/widgets/contact_details_widget.dart';
// import 'package:bookmytask/feature/task/providers/fetch_booking_confirmed.dart';
//
// class PlanDetailsBody extends ConsumerStatefulWidget {
//   const PlanDetailsBody({
//     super.key,
//     required this.packageBookingId,
//     required this.onRefresh,
//     required this.scrollController,
//     required this.onRenew,
//     required this.onBookNow,
//     required this.isLoading,
//   });
//
//   final int packageBookingId;
//   final Future<void> Function() onRefresh;
//   final ScrollController scrollController;
//   final Function(UserPackage) onRenew;
//   final Function(UserPackage) onBookNow;
//   final bool isLoading;
//
//   @override
//   ConsumerState<PlanDetailsBody> createState() => _PlanDetailsBodyState();
// }
//
// class _PlanDetailsBodyState extends ConsumerState<PlanDetailsBody> {
//   @override
//   Widget build(BuildContext context) {
//     final bookingPackage = ref.watch(fetchPackageBookingDetailProvider(widget.packageBookingId));
//
//     return RefreshIndicator(
//       onRefresh: widget.onRefresh,
//       color: AppColors.primary,
//       child: SingleChildScrollView(
//         controller: widget.scrollController,
//         physics: const AlwaysScrollableScrollPhysics(),
//         child: bookingPackage.when(
//           data: (packageData) {
//             if (packageData.isEmpty) {
//               return const Center(child: Text('No booking details found.'));
//             }
//
//             final userPackage = packageData.first;
//             final expiryDate = userPackage.expiryAt;
//             final isExpired = expiryDate != null && expiryDate.isBefore(DateTime.now());
//             final isCompleted = (userPackage.primaryTotal == userPackage.primaryUsed) ||
//                              (userPackage.secondaryTotal != null &&
//                               userPackage.secondaryUsed != null &&
//                               userPackage.secondaryTotal == userPackage.secondaryUsed);
//
//             return SymmetricPadding(
//               vertical: 24,
//               horizontal: 16,
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   _buildHeader(userPackage, isExpired, isCompleted),
//                   verticalSpaceMedium,
//                   _buildPackageInfo(userPackage),
//                   verticalSpaceMedium,
//                   _buildStatusContainer(userPackage, isExpired, isCompleted),
//                   verticalSpaceMedium,
//                   const ClubCard(),
//                   verticalSpaceMedium,
//                   _ServiceBookingsList(userPackage: userPackage, isExpired: isExpired, isCompleted: isCompleted),
//                   _buildActionButton(userPackage, isExpired, isCompleted),
//                 ],
//               ),
//             );
//           },
//           error: (er, st) => Center(
//             child: Padding(
//               padding: const EdgeInsets.all(16.0),
//               child: Text(
//                 'Error loading booking details: ${er.toString()}',
//                 style: appTextTheme.labelMedium?.copyWith(color: Colors.red),
//               ),
//             ),
//           ),
//           loading: () => const Center(child: PlanDetailShimmer()),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildHeader(UserPackage userPackage, bool isExpired, bool isCompleted) {
//     String statusText = isExpired ? "Expired" : (isCompleted ? "Completed" : "Active");
//     Color statusColor = isExpired ? Colors.red : (isCompleted ? Colors.green : const Color(0xFF6A6A6A));
//
//     return Row(
//       children: [
//         InkWell(
//           onTap: () => Navigator.pop(context),
//           child: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
//         ),
//         Text("Booking #${userPackage.id}", style: appTextTheme.titleSmall),
//         const Spacer(),
//         Text(
//           statusText,
//           style: appTextTheme.titleSmall?.copyWith(color: statusColor),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildPackageInfo(UserPackage userPackage) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           userPackage.package?.name ?? "Quarterly maintenance package",
//           style: appTextTheme.bodyMedium?.copyWith(color: AppColors.primary),
//         ),
//         verticalSpaceRegular,
//         Text(
//           userPackage.package?.categoryNames?.join(' / ') ?? '',
//           style: appTextTheme.displaySmall?.copyWith(color: const Color(0xff6A6A6A)),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildStatusContainer(UserPackage userPackage, bool isExpired, bool isCompleted) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
//       decoration: BoxDecoration(
//         color: isExpired ? const Color(0xffFF9800) : const Color(0XFFF2F2F2),
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               if (!isExpired) ...[
//                 Text(
//                   (userPackage.pricingBreakdown?.total ?? 0).toString(),
//                   style: appTextTheme.headlineSmall?.copyWith(color: const Color(0xff6A6A6A)),
//                 ),
//               ],
//               if (isExpired) ...[
//                 Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       "Expired on ${AppUtils.simpleFormatDateWithYear(userPackage.expiryAt)}",
//                       style: appTextTheme.headlineSmall?.copyWith(color: Colors.red),
//                     ),
//                     verticalSpaceRegular,
//                     Text(
//                       "You saved ₹xxxx with this package!",
//                       style: appTextTheme.bodyMedium?.copyWith(color: Colors.white),
//                     ),
//                   ],
//                 ),
//               ] else ...[
//                 Text(
//                   isCompleted
//                       ? "Completed on ${AppUtils.simpleFormatDateWithYear(userPackage.expiryAt)}"
//                       : "Valid until ${AppUtils.simpleFormatDateWithYear(userPackage.expiryAt)}",
//                   style: appTextTheme.headlineSmall?.copyWith(
//                     color: isCompleted ? Colors.green : const Color(0xff6A6A6A),
//                   ),
//                 ),
//               ],
//             ],
//           ),
//           if (!isExpired) ...[
//             verticalSpaceSmall,
//             ProgressIndicatorBar(
//               isFromPackageDetail: true,
//               primaryTotal: userPackage.primaryTotal ?? 0,
//               primaryUsed: userPackage.primaryUsed ?? 0,
//               primaryUnit: userPackage.primaryUnit ?? "",
//               secondaryTotal: userPackage.secondaryTotal,
//               secondaryUnit: userPackage.secondaryUnit,
//               secondaryUsed: userPackage.secondaryUsed,
//               date: userPackage.expiryAt ?? DateTime.now(),
//             ),
//           ],
//         ],
//       ),
//     );
//   }
//
//   Widget _buildActionButton(UserPackage userPackage, bool isExpired, bool isCompleted) {
//     if (isExpired || isCompleted) {
//       return AppUtils.ContainerActionButton(
//         context: context,
//         text: "Renew now to continue saving",
//         isLoading: widget.isLoading,
//         onPressed: () => widget.onRenew(userPackage),
//       );
//     }
//
//     return AppUtils.ContainerActionButton(
//       context: context,
//       text: "Book now",
//       isLoading: widget.isLoading,
//       onPressed: () => widget.onBookNow(userPackage),
//     );
//   }
// }
//
// class _ServiceBookingsList extends ConsumerWidget {
//   const _ServiceBookingsList({
//     required this.userPackage,
//     required this.isExpired,
//     required this.isCompleted,
//   });
//
//   final UserPackage userPackage;
//   final bool isExpired;
//   final bool isCompleted;
//
//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final bookingService = ref.watch(fetchAllServiceBookingProfileProvider(userPackage.id));
//
//     return bookingService.when(
//       data: (bookings) {
//         if (bookings.isEmpty) {
//           return Center(
//             child: Text(
//               'No booked services found.',
//               style: appTextTheme.labelMedium?.copyWith(color: AppColors.primary),
//             ),
//           );
//         }
//
//         return ListView.builder(
//           shrinkWrap: true,
//           physics: const NeverScrollableScrollPhysics(),
//           scrollDirection: Axis.vertical,
//           itemCount: bookings.length,
//           itemBuilder: (context, index) {
//             final booking = bookings[index];
//             return Padding(
//               padding: const EdgeInsets.only(bottom: 16),
//               child: BookingCard(
//                 booking: booking,
//                 isPlanExpiredOrCompleted: isExpired || isCompleted,
//               ),
//             );
//           },
//         );
//       },
//       error: (error, _) => Text('Error loading service bookings: $error'),
//       loading: () => const PlanDetailShimmer(),
//     );
//   }
// }
