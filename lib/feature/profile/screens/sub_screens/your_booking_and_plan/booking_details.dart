import 'package:auto_route/annotations.dart';
import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/widgets/common_model_sheet.dart';
import 'package:bookmytask/feature/profile/provider/user_action_booking_provider.dart';
import 'package:bookmytask/feature/profile/repository/profile_repository.dart';
import 'package:bookmytask/feature/profile/screens/sub_screens/your_booking_and_plan/post_addon_payment_page.dart';
import 'package:bookmytask/feature/task/providers/fetch_booking_confirmed.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../../../core/constants/prefs_keys.dart';
import '../../../../../core/provider/shared_prefs_provider.dart';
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
import 'package:fluttertoast/fluttertoast.dart';
import 'package:bookmytask/feature/task/models/booking_model.dart';
import 'package:bookmytask/feature/task/widgets/sub_widget/task_schedule_widget.dart';
import 'package:bookmytask/feature/task/providers/booking_notifier.dart';

@RoutePage()
class BookingDetailsPage extends ConsumerStatefulWidget {
  const BookingDetailsPage({required this.bookingId, super.key});
  final int bookingId;

  @override
  ConsumerState<BookingDetailsPage> createState() => _BookingDetailsPageState();
}

class _BookingDetailsPageState extends ConsumerState<BookingDetailsPage> {
  bool _isExpanded = false;

  bool _isBookingCancelled(String? status) {
    return status?.toLowerCase() == 'cancelled';
  }

  bool _isBookingCompleted(String? status) {
    return status?.toLowerCase() == 'completed';
  }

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
    final pendingAddonActions =
        ref.watch(pendingAddonActionsProvider(widget.bookingId));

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
        bottom: false,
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
                                AppUtils.formatStatus(data.status ?? "Booked"),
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
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      "Task details",
                                      style: appTextTheme.bodyMedium
                                          ?.copyWith(color: AppColors.primary),
                                    ),
                                    Text(
                                      "Booking ID #${data.id.toString()}",
                                      style: appTextTheme.headlineSmall
                                          ?.copyWith(
                                              color: AppColors.secondary),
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
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          data.service?.name ??
                                              'Electrical Service',
                                          style: appTextTheme.titleSmall
                                              ?.copyWith(
                                                  color: AppColors.primary,
                                                  fontSize: 18),
                                        ),
                                        verticalSpaceTiny,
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
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          // Additional Addons Verification Section - Show when there are pending addon actions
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
                                    editOntap:
                                        !_isBookingCancelled(data.status) &&
                                            !_isBookingCompleted(data.status),
                                    addNote: false,
                                    onTap: _isBookingCancelled(data.status) &&
                                            _isBookingCompleted(data.status)
                                        ? null
                                        : () async {
                                            await handleRescheduleTask(
                                                context, data, ref);
                                          }),
                                verticalSpaceSmall,
                                const Divider(),
                                verticalSpaceSmall,
                                bookingInfoCard(context, Icons.edit_outlined,
                                    "Note for the task man", data.note ?? "N/A",
                                    editOntap:
                                        !_isBookingCancelled(data.status) &&
                                            !_isBookingCompleted(data.status),
                                    addNote: true,
                                    onTap: _isBookingCancelled(data.status) &&
                                            _isBookingCompleted(data.status)
                                        ? null
                                        : () {
                                            final hasNote = data.note != null &&
                                                data.note!.isNotEmpty;
                                            showModalBottomSheet(
                                              context: context,
                                              isScrollControlled: true,
                                              backgroundColor:
                                                  Colors.transparent,
                                              builder: (context) =>
                                                  BookingNoteModelSheet(
                                                isUpdate: hasNote,
                                                currentNote: data.note,
                                                bookingId: widget.bookingId,
                                                onNoteUpdated: () {
                                                  // Refresh the booking data after note update
                                                  ref.invalidate(
                                                      bookingConfirmedProvider(
                                                          widget.bookingId));
                                                },
                                              ),
                                            );
                                          })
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
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      "Payment details",
                                      style: appTextTheme.bodyMedium
                                          ?.copyWith(color: AppColors.primary),
                                    ),
                                    // Conditional discount banner
                                    Builder(
                                      builder: (context) {
                                        final isMembershipDiscount = data
                                                .pricingBreakdown.discounts
                                                ?.any((discount) =>
                                                    discount
                                                        .isMembershipDiscount ==
                                                    true) ??
                                            false;
                                        final discountAmount = isMembershipDiscount
                                            ? data.pricingBreakdown
                                                .totalMembershipDiscountAvailed
                                            : data.pricingBreakdown
                                                .totalNonMembershipDiscountAvailed;

                                        if (discountAmount != null &&
                                            discountAmount > 0) {
                                          if (isMembershipDiscount) {
                                            // Use the existing SVG for membership discount
                                            return Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 12,
                                                      vertical: 6),
                                              decoration: BoxDecoration(
                                                gradient: const LinearGradient(
                                                    begin: Alignment.topCenter,
                                                    end: Alignment.bottomCenter,
                                                    colors: [
                                                      Color(0xff61007D),
                                                      Color(0xffB000E3),
                                                    ]),
                                                borderRadius:
                                                    BorderRadius.circular(5),
                                              ),
                                              child: Text(
                                                "You saved ₹${discountAmount.toStringAsFixed(0)} with BMT club! ",
                                                style: appTextTheme.titleSmall
                                                    ?.copyWith(
                                                  fontSize: 12,
                                                  decorationColor:
                                                      const Color(0xFFF8AF3C),
                                                  foreground: Paint()
                                                    ..shader =
                                                        const LinearGradient(
                                                      colors: [
                                                        Color(0xFFFFEA75),
                                                        Color(0xFFFEE66C),
                                                        Color(0xFFFDD84E),
                                                        Color(0xFFF8AF3C),
                                                        Color(0xFFBD7611),
                                                      ],
                                                      stops: [
                                                        0.0,
                                                        0.25,
                                                        0.5,
                                                        0.75,
                                                        1.0
                                                      ],
                                                    ).createShader(
                                                      const Rect.fromLTWH(0.0,
                                                          0.0, 400.0, 300.0),
                                                    ),
                                                ),
                                              ),
                                            );
                                          } else {
                                            // Simple banner for non-membership discount
                                            return Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 12,
                                                      vertical: 6),
                                              decoration: BoxDecoration(
                                                color: Colors.grey[300],
                                                borderRadius:
                                                    BorderRadius.circular(5),
                                              ),
                                              child: Text(
                                                "You saved ₹${discountAmount.toStringAsFixed(0)}! ",
                                                style: appTextTheme.titleSmall
                                                    ?.copyWith(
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
                                              data.pricingBreakdown.discounts
                                                          ?.any((discount) =>
                                                              discount
                                                                  .isMembershipDiscount ==
                                                              true) ??
                                                      false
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
                                            (data.pricingBreakdown
                                                            .walletDeduction ==
                                                        null ||
                                                    data.pricingBreakdown
                                                            .walletDeduction ==
                                                        0)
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
                              if (_isBookingCompleted(data.status) == false)
                                OutlinedButton(
                                  onPressed: _isBookingCancelled(data.status)
                                      ? null
                                      : () {
                                          CancellationBottomSheet(
                                            context: context,
                                            bookingId: widget.bookingId,
                                            onReschedule: () async {
                                              await handleRescheduleTask(
                                                  context, data, ref);
                                            },
                                          ).show();
                                        },
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Colors.red,
                                    side: const BorderSide(color: Colors.red),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  child: Text(
                                    _isBookingCancelled(data.status)
                                        ? 'Cancelled'
                                        : 'Cancel booking',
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

            // OTP container - show based on booking status
            bookingConfirmDetails.when(
              data: (data) {
                // Only show OTP container if booking is not cancelled 
                if (_isBookingCancelled(data.status)) {
                  return const SizedBox.shrink();
                }

                return Container(
                  padding:
                      const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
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
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    title,
                                    style: appTextTheme.bodyMedium
                                        ?.copyWith(color: AppColors.primary),
                                  ),
                                  Text(
                                    otpValue,
                                    style: appTextTheme.bodyMedium
                                        ?.copyWith(color: otpColor),
                                  ),
                                ],
                              );
                            },
                            error: (er, st) => Text(er.toString()),
                            loading: () => const SizedBox.shrink());
                      },
                      error: (er, st) => Text(er.toString()),
                      loading: () => const SizedBox.shrink()),
                );
              },
              loading: () => const SizedBox.shrink(),
              error: (error, stackTrace) => const SizedBox.shrink(),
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
    void Function()? onTap,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Icon(
          icon,
          color: AppColors.thirdColor,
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
                body.isEmpty ? "N/A" : body,
                style: appTextTheme.headlineSmall
                    ?.copyWith(color: AppColors.secondary, fontSize: 16),
              ),
              if (editOntap == true) ...[
                verticalSpaceSmall,
                InkWell(
                  onTap: onTap,
                  child: Row(
                    children: [
                      Text(
                        addNote
                            ? (body == "N/A" ? "Add note" : "Edit note")
                            : "Reschedule task",
                        style: appTextTheme.titleSmall?.copyWith(
                          color: AppColors.primary,
                          fontSize: 14,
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
              ]
            ],
          ),
        )
      ],
    );
  }

  Future<void> handleRescheduleTask(
      BuildContext context, BookingModel data, WidgetRef ref) async {
    final currentScheduleTime = data.scheduleSlot?.toLocal();

    // Check if the current schedule time is less than 3 hours away
    final now = DateTime.now();
    final difference = currentScheduleTime!.difference(now);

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

    await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => TaskScheduleModelSheet(
        isRescheduling: true,
        bookingId: widget.bookingId,
        currentScheduleTime: currentScheduleTime,
      ),
    );
    ref.read(bookingProvider.notifier).reset();
  }
}

class AdditionalAddonsVerification extends ConsumerWidget {
  const AdditionalAddonsVerification(
      {required this.actions, required this.bookingId, super.key});

  final List<UserBookingAction> actions;
  final int bookingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Check if there's a payment action required
    final hasPaymentAction = actions.any((action) =>
        action.actionType == 'payment_required');
        
    // Check if there are any pending payments based on action status
    final isPaymentPending = hasPaymentAction && actions.any((action) => action.status == 'pending');

    final hasOtpPending = actions.any((action) =>
        action.actionType == 'otp_verification_pending' &&
        action.status == 'pending');

    final addonOtp = ref.watch(addonVerificationOtpProvider(bookingId));
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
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
            onTap: isPaymentPending
                ? () {
                    // Navigate to PostAddonPaymentPage
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => PostAddonPaymentPage(
                                  bookingId: bookingId,
                                )));
                  }
                : null,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  isPaymentPending
                      ? "Make Payment for addons"
                      : "Payment Completed",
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
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Verification Code for addons",
                      style: appTextTheme.titleSmall
                          ?.copyWith(color: Colors.white),
                    ),
                    addonOtp.when(
                      data: (otp) {
                        if (otp != null && !isPaymentPending) {
                          return Text(
                            otp.otp,
                            style: appTextTheme.titleSmall
                                ?.copyWith(color: Colors.white),
                          );
                        }
                        return const Icon(Icons.lock_outline,
                            color: Colors.white);
                      },
                      loading: () =>
                          const Icon(Icons.lock_outline, color: Colors.white),
                      error: (error, stack) =>
                          const Icon(Icons.lock_outline, color: Colors.white),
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

class BookingNoteModelSheet extends StatefulWidget {
  const BookingNoteModelSheet({
    required this.isUpdate,
    required this.currentNote,
    required this.bookingId,
    required this.onNoteUpdated,
    super.key,
  });

  final bool isUpdate;
  final String? currentNote;
  final int bookingId;
  final VoidCallback onNoteUpdated;

  @override
  State<BookingNoteModelSheet> createState() => _BookingNoteModelSheetState();
}

class _BookingNoteModelSheetState extends State<BookingNoteModelSheet> {
  bool _isKeyboardVisible = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 200), () {
        if (mounted) {
          final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
          setState(() {
            _isKeyboardVisible = keyboardHeight > 0;
          });
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    if ((keyboardHeight > 0) != _isKeyboardVisible) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            _isKeyboardVisible = keyboardHeight > 0;
          });
        }
      });
    }

    final isDesktopView = ResponsiveBreakpoints.of(context).largerThan(TABLET);
    final isMobileView = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
    final initialSize = _isKeyboardVisible ? 0.65 : 0.35;
    if (isDesktopView || !isMobileView) {
      return CommonWebModalSheet(
        child: SizedBox(
          child: IntrinsicHeight(
            child: BookingNoteContentWeb(
              isUpdate: widget.isUpdate,
              currentNote: widget.currentNote,
              bookingId: widget.bookingId,
              onNoteUpdated: widget.onNoteUpdated,
              scrollController: ScrollController(),
              isKeyboardVisible: _isKeyboardVisible,
            ),
          ),
        ),
      );
    }
    return Scaffold(
      backgroundColor: Colors.transparent,
      resizeToAvoidBottomInset: true,
      body: DraggableScrollableSheet(
        initialChildSize: kIsWeb ? 0.4 : initialSize,
        minChildSize: kIsWeb ? 0.4 : 0.35,
        maxChildSize: 0.94,
        snapSizes: const [kIsWeb ? 0.4 : 0.35, 0.7, 0.94],
        snap: true,
        builder: (context, scrollController) {
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                top: -28,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 12),
                    width: 48,
                    height: 8,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                ),
              ),
              BookingNoteContent(
                isUpdate: widget.isUpdate,
                currentNote: widget.currentNote,
                bookingId: widget.bookingId,
                onNoteUpdated: widget.onNoteUpdated,
                scrollController: scrollController,
                isKeyboardVisible: _isKeyboardVisible,
              ),
            ],
          );
        },
      ),
    );
  }
}

class BookingNoteContent extends ConsumerStatefulWidget {
  const BookingNoteContent({
    required this.scrollController,
    required this.isUpdate,
    required this.currentNote,
    required this.bookingId,
    required this.onNoteUpdated,
    this.isKeyboardVisible = false,
    super.key,
  });

  final bool isUpdate;
  final String? currentNote;
  final int bookingId;
  final VoidCallback onNoteUpdated;
  final ScrollController scrollController;
  final bool isKeyboardVisible;

  @override
  ConsumerState<BookingNoteContent> createState() => _BookingNoteContentState();
}

class _BookingNoteContentState extends ConsumerState<BookingNoteContent> {
  final TextEditingController _noteController = TextEditingController();
  final ValueNotifier<bool> _isLoadingNotifier = ValueNotifier<bool>(false);
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    if (widget.currentNote != null &&
        widget.currentNote!.isNotEmpty &&
        widget.currentNote != "N/A") {
      _noteController.text = widget.currentNote!;
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    _isLoadingNotifier.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: SingleChildScrollView(
              controller: widget.scrollController,
              child: UpdateBookingNote(
                  isUpdate: widget.isUpdate,
                  noteController: _noteController,
                  focusNode: _focusNode),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SizedBox(
              width: double.infinity,
              child: ValueListenableBuilder<bool>(
                  valueListenable: _isLoadingNotifier,
                  builder: (context, isLoading, _) {
                    return ElevatedButton(
                      onPressed: isLoading
                          ? null
                          : () async {
                              _isLoadingNotifier.value = true;
                              try {
                                final note = _noteController.text.trim();
                                final userId = ref
                                    .read(prefsProvider)
                                    .getString(PrefKeys.userId);
                                if (userId != null) {
                                  await ref
                                      .read(profileRepositoryProvider)
                                      .updateNote(
                                        userId: userId,
                                        bookingId: widget.bookingId,
                                        note: note,
                                      );
                                  widget.onNoteUpdated();
                                  Fluttertoast.showToast(
                                    msg: widget.isUpdate
                                        ? 'Note updated successfully'
                                        : 'Note added successfully',
                                    toastLength: Toast.LENGTH_SHORT,
                                    gravity: ToastGravity.BOTTOM,
                                    backgroundColor: Colors.green,
                                    textColor: Colors.white,
                                  );

                                  Navigator.pop(context);
                                } else {
                                  Fluttertoast.showToast(
                                    msg:
                                        'Unable to update note. Please try again.',
                                    toastLength: Toast.LENGTH_SHORT,
                                    gravity: ToastGravity.BOTTOM,
                                    backgroundColor: Colors.red,
                                    textColor: Colors.white,
                                  );
                                }
                              } catch (e) {
                                Fluttertoast.showToast(
                                  msg: 'Failed to update note: ${e.toString()}',
                                  toastLength: Toast.LENGTH_SHORT,
                                  gravity: ToastGravity.BOTTOM,
                                  backgroundColor: Colors.red,
                                  textColor: Colors.white,
                                );
                              } finally {
                                _isLoadingNotifier.value = false;
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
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
                              widget.isUpdate ? "Update" : "Submit",
                              style: appTextTheme.bodyMedium
                                  ?.copyWith(color: Colors.white),
                            ),
                    );
                  }),
            ),
          ),
        ],
      ),
    );
  }
}

class BookingNoteContentWeb extends ConsumerStatefulWidget {
  const BookingNoteContentWeb({
    required this.scrollController,
    required this.isUpdate,
    required this.currentNote,
    required this.bookingId,
    required this.onNoteUpdated,
    this.isKeyboardVisible = false,
    super.key,
  });

  final bool isUpdate;
  final String? currentNote;
  final int bookingId;
  final VoidCallback onNoteUpdated;
  final ScrollController scrollController;
  final bool isKeyboardVisible;

  @override
  ConsumerState<BookingNoteContentWeb> createState() =>
      _BookingNoteContentWebState();
}

class _BookingNoteContentWebState extends ConsumerState<BookingNoteContentWeb> {
  final TextEditingController _noteController = TextEditingController();
  final ValueNotifier<bool> _isLoadingNotifier = ValueNotifier<bool>(false);
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    if (widget.currentNote != null &&
        widget.currentNote!.isNotEmpty &&
        widget.currentNote != "N/A") {
      _noteController.text = widget.currentNote!;
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    _isLoadingNotifier.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  double getDialogWidth(BuildContext context) {
    final isDesktopView = ResponsiveBreakpoints.of(context).largerThan(TABLET);
    final isTabView =
        ResponsiveBreakpoints.of(context).between(MOBILE, DESKTOP);
    final screenWidth = MediaQuery.of(context).size.width;

    // For very large screens (desktop)
    if (isDesktopView) {
      return 500; // Fixed width for large desktop screens
    }
    // For medium screens (tablet/small desktop)
    else if (isTabView) {
      return screenWidth * 0.5; // 50% of screen width
    }
    // For small screens (should not reach here as we use mobile view)
    else {
      return screenWidth * 0.9; // 90% of screen width
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: getDialogWidth(context),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          UpdateBookingNote(
              isUpdate: widget.isUpdate,
              noteController: _noteController,
              focusNode: _focusNode),
          verticalSpaceMedium,
          SizedBox(
            width: double.infinity,
            child: ValueListenableBuilder<bool>(
                valueListenable: _isLoadingNotifier,
                builder: (context, isLoading, _) {
                  return ElevatedButton(
                    onPressed: isLoading
                        ? null
                        : () async {
                            _isLoadingNotifier.value = true;
                            try {
                              final note = _noteController.text.trim();
                              final userId = ref
                                  .read(prefsProvider)
                                  .getString(PrefKeys.userId);
                              if (userId != null) {
                                await ref
                                    .read(profileRepositoryProvider)
                                    .updateNote(
                                      userId: userId,
                                      bookingId: widget.bookingId,
                                      note: note,
                                    );
                                widget.onNoteUpdated();
                                Fluttertoast.showToast(
                                  msg: widget.isUpdate
                                      ? 'Note updated successfully'
                                      : 'Note added successfully',
                                  toastLength: Toast.LENGTH_SHORT,
                                  gravity: ToastGravity.BOTTOM,
                                  backgroundColor: Colors.green,
                                  textColor: Colors.white,
                                );

                                Navigator.pop(context);
                              } else {
                                Fluttertoast.showToast(
                                  msg:
                                      'Unable to update note. Please try again.',
                                  toastLength: Toast.LENGTH_SHORT,
                                  gravity: ToastGravity.BOTTOM,
                                  backgroundColor: Colors.red,
                                  textColor: Colors.white,
                                );
                              }
                            } catch (e) {
                              Fluttertoast.showToast(
                                msg: 'Failed to update note: ${e.toString()}',
                                toastLength: Toast.LENGTH_SHORT,
                                gravity: ToastGravity.BOTTOM,
                                backgroundColor: Colors.red,
                                textColor: Colors.white,
                              );
                            } finally {
                              _isLoadingNotifier.value = false;
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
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
                            widget.isUpdate ? "Update" : "Submit",
                            style: appTextTheme.bodyMedium
                                ?.copyWith(color: Colors.white),
                          ),
                  );
                }),
          ),
        ],
      ),
    );
  }
}

class UpdateBookingNote extends StatelessWidget {
  const UpdateBookingNote({
    required this.isUpdate,
    super.key,
    required TextEditingController noteController,
    required FocusNode focusNode,
  })  : _noteController = noteController,
        _focusNode = focusNode;

  final TextEditingController _noteController;
  final FocusNode _focusNode;
  final bool isUpdate;

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);

    return Padding(
      padding:
          kIsWeb && !isMobile ? EdgeInsets.zero : const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
              isUpdate
                  ? "Update a note for the taskman"
                  : "Add a note for the taskman",
              style:
                  appTextTheme.titleMedium?.copyWith(color: AppColors.primary)),
          verticalSpaceMedium,
          TextField(
            controller: _noteController,
            focusNode: _focusNode,
            maxLines: 5,
            decoration: InputDecoration(
              hintText: 'Leave your message here',
              hintStyle: TextStyle(color: Colors.grey[400]),
              filled: true,
              fillColor: Colors.grey[50],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.primary),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
