import 'package:auto_route/annotations.dart';
import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/feature/profile/provider/user_action_booking_provider.dart';
import 'package:bookmytask/feature/profile/screens/sub_screens/your_booking_and_plan/post_addon_payment_page.dart';
import 'package:bookmytask/feature/task/providers/fetch_booking_confirmed.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/text_theme.dart';
import '../../../../../core/utility/app_utiles.dart';
import '../../../../../core/utility/design_utility.dart';
import '../../../../../core/widgets/symmetric_padding.dart';
import '../../../../../core/widgets/loader.dart';
import '../../../../service/web_widgets/bmt_assurance.dart';
import '../../../../user/model/address_model.dart';
import '../../../provider/booking_otp_provider.dart';
import '../../../widgets/contact_details_widget.dart';
import '../../../model/user_action_booking.dart';

@RoutePage()
class BookingDetailsPage extends ConsumerStatefulWidget {
  const BookingDetailsPage({required this.bookingId, super.key});
  final int bookingId;

  @override
  ConsumerState<BookingDetailsPage> createState() => _BookingDetailsPageState();
}

class _BookingDetailsPageState extends ConsumerState<BookingDetailsPage> {
  bool _isExpanded = false;

  Widget bmtAssuranceInfoRow({
    required IconData leadingIcon,
    required String leadingText,
    required IconData trailingIcon,
    required String trailingText,
  }) {
    return Row(
      children: [
        Icon(leadingIcon, color: const Color(0xFFFFBB00), size: 20),
        horizontalSpaceSmall,
        Text(
          leadingText,
          style: appTextTheme.displaySmall?.copyWith(color: Colors.black),
        ),
        const Spacer(),
        Icon(trailingIcon, color: const Color(0xFFFFBB00), size: 20),
        horizontalSpaceSmall,
        Text(trailingText,
            style: appTextTheme.displaySmall?.copyWith(color: Colors.black)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final bookingConfirmDetails =
        ref.watch(bookingConfirmedProvider(widget.bookingId ?? 0));
    final startBooking = ref.watch(bookingStartOtpProvider(widget.bookingId));
    final endBooking = ref.watch(bookingEndOtpProvider(widget.bookingId));

    // Watch for pending addon actions
    final pendingAddonActions = ref.watch(pendingAddonActionsProvider(widget.bookingId));
    
    // Debug: Watch all user actions to see what's available
    final allUserActions = ref.watch(userActionsBookingRealtimeProvider(widget.bookingId));
    
    // Debug print all user actions
    allUserActions.whenData((actions) {
      print("=== DEBUG: ALL USER ACTIONS for booking ${widget.bookingId} ===");
      print("Total actions: ${actions.length}");
      for (var action in actions) {
        print("Action Type: ${action.actionType}, Status: ${action.status}, Action: ${action.action}");
      }
      print("=== END ALL USER ACTIONS DEBUG ===");
    });

    // Check if any of the main providers are loading
    final isAnyLoading = bookingConfirmDetails.isLoading || 
                        startBooking.isLoading || 
                        endBooking.isLoading;

    if (isAnyLoading) {
      return const Scaffold(
        body: CommonLoader(),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: bookingConfirmDetails.when(
                data: (data) {
                  return SingleChildScrollView(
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
                                "Booking #${data.id}",
                                style: appTextTheme.titleSmall,
                              ),
                              const Spacer(),
                              Text(
                                "Booked",
                                style: appTextTheme.titleSmall?.copyWith(
                                  color: const Color(0xFF6A6A6A),
                                ),
                              ),
                            ],
                          ),
                          verticalSpaceMedium,
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0XFFF2F2F2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      "Task details",
                                      style: appTextTheme.bodyMedium
                                          ?.copyWith(color: AppColors.primary),
                                    ),
                                    Text(
                                      "Booking ID #${data.id.toString()}",
                                      style: appTextTheme.headlineSmall
                                          ?.copyWith(color: AppColors.secondary),
                                    )
                                  ],
                                ),
                                verticalSpaceMedium,
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(
                                      Icons.electrical_services_rounded,
                                      color: Color(0xffD9D9D9),
                                    ),
                                    horizontalSpaceSmall,
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        // Text(
                                        //   data.service?.name ??
                                        //       'Electrical Service',
                                        //   style: appTextTheme.titleSmall
                                        //       ?.copyWith(
                                        //       color: AppColors.primary,
                                        //       fontSize: 18),
                                        // ),
                                        // verticalSpaceTiny,
                                        Row(
                                          children: [
                                            Text(
                                              data.service?.type ??
                                                  'Inspection visit',
                                              style: appTextTheme.headlineSmall
                                                  ?.copyWith(
                                                color: const Color(0xFF6A6A6A),
                                              ),
                                            ),
                                            Text(
                                              ' | ',
                                              style: appTextTheme.headlineSmall
                                                  ?.copyWith(
                                                color: const Color(0xFF6A6A6A),
                                              ),
                                            ),
                                            Text(
                                              '${data.service?.price ?? 1} hour',
                                              style: appTextTheme.headlineSmall
                                                  ?.copyWith(
                                                color: const Color(0xFF6A6A6A),
                                              ),
                                            ),
                                          ],
                                        ),
                                        verticalSpaceTiny,
                                        InkWell(
                                          onTap: () {
                                            // showModalBottomSheet(
                                            //   context: context,
                                            //   isScrollControlled: true,
                                            //   backgroundColor:
                                            //       Colors.transparent,
                                            //   builder: (context) =>
                                            //       AddTaskModelSheet(
                                            //     isYourTaskList: true,
                                            //     service: service,
                                            //   ),
                                            // );
                                          },
                                          child: Row(
                                            children: [
                                              Text(
                                                'Edit Add-ons',
                                                style:
                                                    appTextTheme.titleSmall?.copyWith(
                                                  color: AppColors.primary,
                                                ),
                                              ),
                                              horizontalSpaceTiny,
                                              const Icon(
                                                Icons.arrow_forward_ios,
                                                size: 16,
                                                color: AppColors.primary,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    // const Spacer(),
                                    // Text(
                                    //   '₹${data.service?.price?.toInt() ?? 0}',
                                    //   style: appTextTheme.headlineSmall
                                    //       ?.copyWith(
                                    //           color: AppColors.secondary,
                                    //           fontSize: 18),
                                    // ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          // Additional Addons Verification Section - Show when there are pending addon actions
                          pendingAddonActions.when(
                            data: (actions) {
                              print("=== DEBUG: Pending addon actions ===");
                              print("Actions count: ${actions.length}");
                              for (var action in actions) {
                                print("Action: ${action.actionType}, Status: ${action.status}, ID: ${action.id}");
                              }
                              print("=== END DEBUG ===");
                              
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
                          const ClubCard(),
                          verticalSpaceMedium,
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0XFFF2F2F2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              children: [
                                bookingInfoCard(
                                    context,
                                    Icons.person_outline_outlined,
                                    "Contact details",
                                    "${data.name} | ${data.phone}"),
                                verticalSpaceSmall,
                                const Divider(),
                                verticalSpaceSmall,
                                bookingInfoCard(
                                    context,
                                    Icons.location_on_outlined,
                                    "Address",
                                    "${data.address?.addressName} \n${AppUtils.formatAddress(data.address ?? AddressModel())}"),
                                verticalSpaceSmall,
                                const Divider(),
                                verticalSpaceSmall,
                                bookingInfoCard(
                                    context,
                                    Icons.calendar_today_outlined,
                                    "Task scheduled for",
                                    AppUtils.formatScheduleDateTime(
                                        data.scheduleSlot?.toUtc().toLocal() ??
                                            DateTime.now()),
                                    editOntap: true,
                                    addNote: false),
                                verticalSpaceSmall,
                                const Divider(),
                                verticalSpaceSmall,
                                bookingInfoCard(context, Icons.edit_outlined,
                                    "Note for the task man", data.note ?? "N/A",
                                    editOntap: true, addNote: true)
                              ],
                            ),
                          ),
                          verticalSpaceMedium,
                          const BmTaskAssuranceCard(),
                          verticalSpaceMedium,
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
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
                                      "Payment details",
                                      style: appTextTheme.bodyMedium
                                          ?.copyWith(color: AppColors.primary),
                                    ),
                                    // Conditional discount banner
                                    Builder(
                                      builder: (context) {
                                        final isMembershipDiscount = data.pricingBreakdown.discounts?.any((discount) => discount.isMembershipDiscount == true) ?? false;
                                        final discountAmount = isMembershipDiscount 
                                            ? data.pricingBreakdown.totalMembershipDiscountAvailed
                                            : data.pricingBreakdown.totalNonMembershipDiscountAvailed;
                                        
                                        if (discountAmount != null && discountAmount > 0) {
                                          if (isMembershipDiscount) {
                                            // Use the existing SVG for membership discount
                                            return Container(
                                              padding: const EdgeInsets.symmetric(
                                                  horizontal: 12, vertical: 6),
                                              decoration: BoxDecoration(
                                                gradient: const LinearGradient(
                                                    begin: Alignment.topCenter,
                                                    end: Alignment.bottomCenter,
                                                    colors: [
                                                      Color(0xff61007D),
                                                      Color(0xffB000E3),
                                                    ]),
                                                borderRadius: BorderRadius.circular(5),
                                              ),
                                              child: Text(
                                                "You saved ₹${discountAmount.toStringAsFixed(0)} with BMT club! ",
                                                style: appTextTheme.titleSmall?.copyWith(
                                                  fontSize: 12,
                                                  decorationColor: const Color(0xFFF8AF3C),
                                                  foreground: Paint()
                                                    ..shader = const LinearGradient(
                                                      colors: [
                                                        Color(0xFFFFEA75),
                                                        Color(0xFFFEE66C),
                                                        Color(0xFFFDD84E),
                                                        Color(0xFFF8AF3C),
                                                        Color(0xFFBD7611),
                                                      ],
                                                      stops: [0.0, 0.25, 0.5, 0.75, 1.0],
                                                    ).createShader(
                                                      const Rect.fromLTWH(0.0, 0.0, 400.0, 300.0),
                                                    ),
                                                ),
                                              ),
                                            );
                                          } else {
                                            // Simple banner for non-membership discount
                                            return Container(
                                              padding: const EdgeInsets.symmetric(
                                                  horizontal: 12, vertical: 6),
                                              decoration: BoxDecoration(
                                                color: Colors.grey[300],
                                                borderRadius: BorderRadius.circular(5),
                                              ),
                                              child: Text(
                                                "You saved ₹${discountAmount.toStringAsFixed(0)}! ",
                                                style: appTextTheme.titleSmall?.copyWith(
                                                  fontSize: 12,
                                                  color: Colors.black87,
                                                ),
                                              ),
                                            );
                                          }
                                        }
                                        return const SizedBox.shrink();
                                      },
                                    ),
                                  ],
                                ),
                                verticalSpaceRegular,
                                Row(
                                  children: [
                                    SvgPicture.asset(SvgPaths.pay),
                                    horizontalSpaceSmall,
                                    Column(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "Payment mode",
                                          style: appTextTheme.titleSmall
                                              ?.copyWith(
                                              color: Colors.black,
                                              fontSize: 14),
                                        ),
                                        verticalSpaceSmall,
                                        Text(
                                          "Amazon pay wallet | ₹${data.pricingBreakdown.total}",
                                          style: appTextTheme.headlineSmall
                                              ?.copyWith(
                                            color: const Color(0xff6A6A6A),
                                          ),
                                        ),
                                      ],
                                    )
                                  ],
                                ),
                                const Divider(),
                                if (_isExpanded)
                                  Column(
                                    children: [
                                      verticalSpaceRegular,
                                      Row(
                                        mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'Total of all tasks',
                                            style: appTextTheme.bodySmall
                                                ?.copyWith(
                                              color: Colors.black,
                                            ),
                                          ),
                                          Text(
                                            '₹ ${data.pricingBreakdown.subtotal?.toStringAsFixed(0)}',
                                            style: appTextTheme.bodySmall
                                                ?.copyWith(
                                              color: Colors.black,
                                            ),
                                          ),
                                        ],
                                      ),
                                      verticalSpaceSmall,
                                      Row(
                                        mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'Taxes',
                                            style: appTextTheme.bodySmall
                                                ?.copyWith(
                                              color: Colors.black,
                                            ),
                                          ),
                                          Text(
                                            '₹ ${data.pricingBreakdown.taxes?.toStringAsFixed(0)}',
                                            style: appTextTheme.bodySmall
                                                ?.copyWith(
                                              color: Colors.black,
                                            ),
                                          ),
                                        ],
                                      ),
                                      verticalSpaceSmall,
                                      Row(
                                        mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            data.pricingBreakdown.discounts?.any((discount) => discount.isMembershipDiscount == true) ?? false
                                                ? 'BMT Club discount'
                                                : 'General discount',
                                            style: appTextTheme.titleSmall),
                                          Text(
                                              '- ₹ ${(data.pricingBreakdown.discounts?.any((discount) => discount.isMembershipDiscount == true) ?? false ? data.pricingBreakdown.totalMembershipDiscountAvailed : data.pricingBreakdown.totalNonMembershipDiscountAvailed)?.toStringAsFixed(0) ?? '0'}',
                                              style: appTextTheme.titleSmall),
                                        ],
                                      ),
                                      verticalSpaceSmall,
                                      Row(
                                        mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text('BMT Wallet Balance',
                                              style: appTextTheme.titleSmall),
                                          Text(
                                            (data.pricingBreakdown.walletDeduction == null || data.pricingBreakdown.walletDeduction == 0)
                                                ? '₹ 0'
                                                : '- ₹ ${data.pricingBreakdown.walletDeduction!.toStringAsFixed(0)}',
                                            style: appTextTheme.titleSmall,
                                          )

                                        ],
                                      ),
                                      verticalSpaceSmall,
                                      const Divider(
                                        color: AppColors.secondary,
                                      ),
                                    ],
                                  ),
                                InkWell(
                                  onTap: () {
                                    setState(() {
                                      _isExpanded = !_isExpanded;
                                    });
                                  },
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      Text(
                                        "Grand total",
                                        style: appTextTheme.titleSmall
                                            ?.copyWith(color: Colors.black),
                                      ),
                                      const Spacer(),
                                      Text(
                                        "₹ ${data.pricingBreakdown.total}",
                                        style: appTextTheme.titleSmall
                                            ?.copyWith(color: Colors.black),
                                      ),
                                      horizontalSpaceTiny,
                                      InkWell(
                                          onTap: () {},
                                          child: const Icon(
                                            Icons.keyboard_arrow_down_sharp,
                                            color: AppColors.secondary,
                                          ))
                                    ],
                                  ),
                                )
                              ],
                            ),
                          ),
                          verticalSpaceMedium,
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Cancellation & reschedule policy',
                                style: appTextTheme.titleSmall
                                    ?.copyWith(color: const Color(0xff6A6A6A)),
                              ),
                              verticalSpaceRegular,
                              Text(
                                "You can cancel or reschedule for free if you do it more than 3 hours before the service or if a task man hasn't been assigned yet. If not, a fee will apply.",
                                style: appTextTheme.headlineSmall?.copyWith(
                                  color: const Color(0xFF6A6A6A),
                                ),
                              ),
                              verticalSpaceRegular,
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
                              verticalSpaceMedium,
                              OutlinedButton(
                                onPressed: () {
                                  CancellationBottomSheet(context: context).show();
                                },
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.red,
                                  side: const BorderSide(color: Colors.red),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                child: Text(
                                  'Cancel booking',
                                  style: appTextTheme.displaySmall?.copyWith(
                                    color: const Color(0xffD70015),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          verticalSpaceMedium,
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Need any help?',
                                style: appTextTheme.bodyMedium?.copyWith(
                                  color: AppColors.primary,
                                ),
                              ),
                              verticalSpaceRegular,
                              const SupportButtonsWidget()
                            ],
                          ),
                          verticalSpaceLarge,
                        ],
                      ),
                    ),
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stackTrace) {
                  return Center(
                    child: Text('Error: ${error.toString()}'),
                  );
                },
              ),
            ),

            Container(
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
              child: startBooking.when(data: (startOtp) {
                return endBooking.when(data: (endOtp) {
                  // Smart OTP Logic:
                  // 1. If start OTP exists and not used, show start OTP
                  // 2. If start OTP is used and end OTP exists but not used, show end OTP
                  // 3. If both are used, show service completed

                  String title = "OTP to start the service";
                  String otpValue = "Waiting...";
                  Color otpColor = AppColors.primary;

                  if (startOtp != null) {
                    if (startOtp.status != 'used') {
                      // Show start OTP until it's verified
                      title = "OTP to start the service";
                      otpValue = startOtp.otp;
                    } else {
                      // Start OTP is verified, check end OTP
                      if (endOtp != null) {
                        if (endOtp.status != 'used') {
                          // Show end OTP until it's verified
                          title = "OTP to end the service";
                          otpValue = endOtp.otp;
                        } else {
                          // Both OTPs verified - service completed
                          title = "Service completed";
                          otpValue = "✓ Done";
                          otpColor = Colors.green;
                        }
                      } else {
                        // Start verified but no end OTP yet
                        title = "Waiting for end OTP";
                        otpValue = "Pending...";
                      }
                    }
                  }

                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(title,
                        style: appTextTheme.bodyMedium
                            ?.copyWith(color: AppColors.primary),
                      ),
                      Text(otpValue,
                        style: appTextTheme.bodyMedium
                            ?.copyWith(color: otpColor),
                      ),
                    ],
                  );

                }, error: (er, st) => Text(er.toString()), loading: () => const SizedBox.shrink());

              }, error: (er,st)=>Text(er.toString()), loading:()=> const SizedBox.shrink()),
            ),
          ],
        ),
      ),
    );
  }

  Widget bookingInfoCard(
    BuildContext context,
    IconData icon,
    String title,
    String body, {
    bool? editOntap,
    bool addNote = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Icon(
          icon,
          color: AppColors.secondary,
        ),
        horizontalSpaceSmall,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: appTextTheme.bodyMedium
                    ?.copyWith(color: Colors.black, fontSize: 14),
              ),
              verticalSpaceSmall,
              Text(
                body,
                style: appTextTheme.headlineSmall
                    ?.copyWith(color: AppColors.secondary, fontSize: 16),
              ),
              if (editOntap == true) ...[
                verticalSpaceSmall,
                InkWell(
                  onTap: () {
                    // Your tap logic
                  },
                  child: Row(
                    children: [
                      Text(
                        addNote ? "Add note" : "Reschedule task",
                        style: appTextTheme.titleSmall?.copyWith(
                          color: AppColors.primary,
                          fontSize: 14,
                        ),
                      ),
                      horizontalSpaceTiny,
                      const Icon(
                        Icons.arrow_forward_ios_rounded,
                        color: AppColors.primary,
                        size: 15,
                      ),
                    ],
                  ),
                ),
              ]
            ],
          ),
        )
      ],
    );
  }
}


class AdditionalAddonsVerification extends ConsumerWidget {
  const AdditionalAddonsVerification({
    required this.actions, 
    required this.bookingId, 
    super.key
  });
  
  final List<UserBookingAction> actions;
  final int bookingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Check if payment is pending or completed
    final isPaymentPending = actions.any((action) => 
      action.actionType == 'payment_required' && action.status == 'pending'
    );
    
    final hasOtpPending = actions.any((action) => 
      action.actionType == 'otp_verification_pending' && action.status == 'pending'
    );
    
    // Watch addon verification OTP
    final addonOtp = ref.watch(addonVerificationOtpProvider(bookingId));
    
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0XFFF2F2F2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            "Pending: Action Required",
            style: appTextTheme.titleSmall,
          ),
          verticalSpaceMedium,
          
          // Payment section
          InkWell(
            onTap: isPaymentPending ? () {
              // Show addon payment page only if payment is pending
              Navigator.push(context, MaterialPageRoute(builder: (context) => PostAddonPaymentPage(
                bookingId: bookingId,
              )));
            } : null, // Disable onTap when payment is completed
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 16),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  isPaymentPending ? "Make Payment for addons" : "Payment Completed",
                  style: appTextTheme.titleSmall?.copyWith(color: Colors.white),
                ),
              ),
            ),
          ),
          
          if (hasOtpPending) ...[
            verticalSpaceRegular,
            // OTP verification section
            InkWell(
              onTap: () {
                // OTP verification functionality can be added here
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 16),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Verification Code for addons",
                      style: appTextTheme.titleSmall?.copyWith(color: Colors.white),
                    ),
                    addonOtp.when(
                      data: (otp) {
                        if (otp != null && !isPaymentPending) {
                          return Text(
                            otp.otp,
                            style: appTextTheme.titleSmall?.copyWith(color: Colors.white),
                          );
                        }
                        return const Icon(Icons.lock_outline, color: Colors.white);
                      },
                      loading: () => const Icon(Icons.lock_outline, color: Colors.white),
                      error: (error, stack) => const Icon(Icons.lock_outline, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
