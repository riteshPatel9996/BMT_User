import 'package:auto_route/annotations.dart';
import 'package:bookmytask/feature/profile/provider/user_action_booking_provider.dart';
import 'package:bookmytask/feature/task/providers/fetch_booking_confirmed.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/text_theme.dart';
import '../../../../../core/utility/design_utility.dart';
import '../../../../../core/widgets/symmetric_padding.dart';
import '../../../../task/models/user_package.dart';
import '../../../widgets/booking_card.dart';
import '../../../widgets/contact_details_widget.dart';
import '../../../provider/booking_otp_provider.dart';

@RoutePage()
class PlanDetailsPage extends ConsumerStatefulWidget {
  const PlanDetailsPage({
    super.key,
    required this.userPackage,
  });
  final UserPackage userPackage;

  @override
  ConsumerState<PlanDetailsPage> createState() => _PlanDetailsPageState();
}

class _PlanDetailsPageState extends ConsumerState<PlanDetailsPage> {
  @override
  Widget build(BuildContext context) {
    final userPackage = widget.userPackage;
    final bookingservice = ref
        .watch(fetchAllPackageServiceBookingProvider(widget.userPackage.id!));
    
    // Get pending addon actions
    final pendingAddonActions = ref.watch(pendingAddonActionsProvider(widget.userPackage.id!));
    // Get booking start OTP
    final bookingStartOtp = ref.watch(bookingStartOtpProvider(widget.userPackage.id!));
    // Get booking end OTP
    final bookingEndOtp = ref.watch(bookingEndOtpProvider(widget.userPackage.id!));

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: SymmetricPadding(
                  vertical: 24,
                  horizontal: 16,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          InkWell(
                            onTap: () => Navigator.pop(context),
                            child: const Icon(
                              Icons.arrow_back_ios_new_rounded,
                              size: 20,
                            ),
                          ),
                          Text(
                            "Booking #${widget.userPackage.id}",
                            style: appTextTheme.titleSmall,
                          ),
                          const Spacer(),
                          Text(
                            "Active",
                            style: appTextTheme.titleSmall?.copyWith(
                              color: const Color(0xFF6A6A6A),
                            ),
                          ),
                        ],
                      ),
                      verticalSpaceMedium,
                      Text(
                        userPackage.package?.name ??
                            "Quarterly maintenance package",
                        style: appTextTheme.bodyMedium
                            ?.copyWith(color: AppColors.primary),
                      ),
                      verticalSpaceRegular,
                      Text(
                        userPackage.package?.categoryNames?.join(' / ') ?? '',
                        style: appTextTheme.displaySmall
                            ?.copyWith(color: const Color(0xff6A6A6A)),
                      ),
                      verticalSpaceMedium,
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 24),
                        decoration: BoxDecoration(
                          color: const Color(0XFFF2F2F2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "₹1100",
                                  style: appTextTheme.headlineSmall?.copyWith(
                                      color: const Color(0xff6A6A6A)),
                                ),
                                Text(
                                  "Valid until 04 Jan 2024",
                                  style: appTextTheme.headlineSmall
                                      ?.copyWith(color: Color(0xff6A6A6A)),
                                ),
                              ],
                            ),
                            verticalSpaceSmall,
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Primary progress indicator
                                Row(
                                  children: List.generate(
                                    userPackage.primaryTotal ?? 0,
                                    (index) => Flexible(
                                      child: Container(
                                        height: 4,
                                        margin: EdgeInsets.only(
                                            right: index ==
                                                    (userPackage.primaryTotal ??
                                                            0) -
                                                        1
                                                ? 0
                                                : 4),
                                        decoration: BoxDecoration(
                                          color: index <
                                                  (userPackage.primaryUsed ?? 0)
                                              ? AppColors.primary
                                              : const Color(0xFFDFC9E4),
                                          borderRadius:
                                              BorderRadius.circular(2),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                // Secondary progress indicator (only if data exists)
                                if ((userPackage.secondaryTotal ?? 0) > 0 &&
                                    userPackage.secondaryUnit != null) ...[
                                  verticalSpaceTiny,
                                  Row(
                                    children: List.generate(
                                      userPackage.secondaryTotal ?? 0,
                                      (index) => Flexible(
                                        child: Container(
                                          height: 4,
                                          margin: EdgeInsets.only(
                                              right: index ==
                                                      (userPackage.secondaryTotal ??
                                                              0) -
                                                          1
                                                  ? 0
                                                  : 4),
                                          decoration: BoxDecoration(
                                            color: index <
                                                    (userPackage
                                                            .secondaryUsed ??
                                                        0)
                                                ? AppColors.secondary
                                                : const Color(0xFFDFC9E4),
                                            borderRadius:
                                                BorderRadius.circular(2),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            verticalSpaceSmall,
                            Text(
                              (userPackage.secondaryTotal ?? 0) > 0 &&
                                      userPackage.secondaryUnit != null
                                  ? "You've used ${userPackage.primaryUsed ?? 0} ${userPackage.primaryUnit ?? ''} and ${userPackage.secondaryUsed ?? 0} ${userPackage.secondaryUnit} of service"
                                  : "You've used ${userPackage.primaryUsed ?? 0} ${userPackage.primaryUnit ?? ''} of service",
                              style: appTextTheme.labelMedium
                                  ?.copyWith(color: AppColors.primary),
                            ),
                          ],
                        ),
                      ),
                      // pendingAddonActions.when(
                      //   data: (actions) => actions.isNotEmpty
                      //       ? Column(
                      //           children: [
                      //             verticalSpaceMedium,
                      //             AdditionalAddonsVerification(isPaymentDone: false),
                      //           ],
                      //         )
                      //       : const SizedBox.shrink(),
                      //   loading: () => const SizedBox.shrink(),
                      //   error: (error, stack) => const SizedBox.shrink(),
                      // ),
                      verticalSpaceMedium,
                      const ClubCard(),
                      verticalSpaceMedium,
                      bookingservice.when(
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
                                itemCount: data.length,
                                itemBuilder: (_, int index) {
                                  final service = data[index];
                                  return BookingCard(
                                    bookingId: 0,
                                    scheduleSlot: '',
                                    status: 'Booked',
                                    // price: service.pricingBreakdown.subtotal.toString(),
                                    price: service.service?.price.toString(),
                                    services: [
                                      ServiceInfo(
                                          icon: Icons.electrical_services,
                                          title: 'Electrician',
                                          serviceName: ""),
                                      ServiceInfo(
                                          icon: Icons.handyman,
                                          title: 'Carpenty',
                                          serviceName: ""),
                                    ],
                                    onBookingDetails: () {},
                                    onBookAgain: () {},
                                  );
                                });
                          },
                          error: (er, st) => Text(er.toString()),
                          loading: () => const CircularProgressIndicator())
                    ],
                  ),
                ),
              ),
            ),
            // OTP Section - Show start OTP or end OTP based on availability
            bookingStartOtp.when(
              data: (startOtp) => bookingEndOtp.when(
                data: (endOtp) => Container(
                  padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                  width: double.infinity,
                  decoration: BoxDecoration(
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
                    color: Colors.white,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        startOtp != null
                            ? "OTP to start the service"
                            : endOtp != null
                                ? "OTP to end the service"
                                : "OTP to start the service",
                        style: appTextTheme.bodyMedium
                            ?.copyWith(color: AppColors.primary),
                      ),
                      startOtp != null
                          ? Text(
                              startOtp.otp,
                              style: appTextTheme.labelMedium
                                  ?.copyWith(color: AppColors.primary),
                            )
                          : endOtp != null
                              ? Text(
                                  endOtp.otp,
                                  style: appTextTheme.labelMedium
                                      ?.copyWith(color: AppColors.primary),
                                )
                              : const Icon(
                                  Icons.lock_outline,
                                  color: AppColors.primary,
                                ),
                    ],
                  ),
                ),
                loading: () => const CircularProgressIndicator(),
                error: (error, stack) => Text(error.toString()),
              ),
              loading: () => Container(
                padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                width: double.infinity,
                decoration: BoxDecoration(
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
                  color: Colors.white,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "OTP to start the service",
                      style: appTextTheme.bodyMedium
                          ?.copyWith(color: AppColors.primary),
                    ),
                    const CircularProgressIndicator(),
                  ],
                ),
              ),
              error: (error, stack) => Container(
                padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                width: double.infinity,
                decoration: BoxDecoration(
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
                  color: Colors.white,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "OTP to start the service",
                      style: appTextTheme.bodyMedium
                          ?.copyWith(color: AppColors.primary),
                    ),
                    const Icon(
                      Icons.lock_outline,
                      color: AppColors.primary,
                    ),
                  ],
                ),
              ),
            ),
            // AppUtils.ContainerActionButton(
            //     context: context,text: "Renew now to continue saving",
            // onPressed: (){}),
          ],
        ),
      ),
    );
  }
}

