import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/symmetric_padding.dart';
import 'package:bookmytask/feature/profile/widgets/verify_modal_sheet.dart';
import 'package:bookmytask/feature/task/models/booking_model.dart';
import 'package:bookmytask/feature/task/models/user_package.dart';
import 'package:bookmytask/feature/task/widgets/cancellation_policy_widget.dart';
import 'package:bookmytask/feature/auth/screens/otp_verification_page.dart';
import 'package:bookmytask/feature/task/repositories/task_repository.dart';
import 'package:bookmytask/feature/task/providers/fetch_booking_confirmed.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:bookmytask/feature/profile/model/booking_detail_model.dart';

import '../../../core/router/app_router.gr.dart';

class ClubCard extends StatelessWidget {
  const ClubCard({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);

    return Container(
      padding:  EdgeInsets.all(isMobile ? 16 :24 ),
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
          SvgPicture.asset(
            SvgPaths.bookMyTaskClubGroupIcon,
          ),
          verticalSpaceRegular,
          Text(
            "Welcome to the club!\nEnjoy 32+ exclusive benefits, all yours to enjoy",
            style: appTextTheme.bodyMedium
                ?.copyWith(color: Colors.white, fontSize:isMobile? 14 :18),
          ),
          verticalSpaceRegular,
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: List.generate(8, (index) {
                return Padding(
                  padding: const EdgeInsets.only(right: 10.0),
                  child: Container(
                    height: 80,
                    width: 80,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.white),
                      borderRadius: BorderRadius.circular(8),
                      image: const DecorationImage(
                        image: AssetImage(
                            AppPaths.livingHome), // dynamic image list
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
          verticalSpaceRegular,
          InkWell(
            onTap: (){
              context.router.push(const BmtClubRoute());
            },
            child: Row(
              children: [
                Text(
                  "Explore benefits",
                  style: appTextTheme.bodyMedium?.copyWith(
                      color: Colors.white,
                      fontSize: isMobile? 16 :18,
                      decoration: TextDecoration.underline),
                ),
                horizontalSpaceTiny,
                const Icon(Icons.arrow_forward_ios_rounded,
                    size: 12, color: Colors.white)
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class PaymentSectionWidget extends StatelessWidget {
  const PaymentSectionWidget({
    super.key,
    this.isWeb = false,
    this.isComeFromBookingDetailConfirmation = false,
    this.bookingDetailsData,
    this.packageData,
    this.isPackage = false,
  });

  final bool? isWeb;
  final bool isComeFromBookingDetailConfirmation;
  final BookingDetailsModel? bookingDetailsData;
  final UserPackage? packageData;
  final bool isPackage;

  @override
  Widget build(BuildContext context) {
    // Check if it's a membership discount
    final isMembershipDiscount = isPackage; //dummy for now

    // final isMembershipDiscount = isPackage
    //     ? (packageData?.pricingBreakdown?.discounts
    //             ?.any((discount) => discount.isMembershipDiscount == true) ??
    //         false)
    //     : (data?.pricingBreakdown.discounts
    //             ?.any((discount) => discount.isMembershipDiscount == true) ??
    //         false);

    // Get discount amount
    final discountAmount = isPackage
        ? (packageData?.pricingBreakdown?.discountTotal ?? 0)
        : (bookingDetailsData?.pricingBreakdown?.discountTotal ?? 0);

    // Get total amount - handle both data types
    final totalAmount = isPackage
        ? _getPackageTotal(packageData)
        : (bookingDetailsData?.pricingBreakdown?.total?.toString() ?? '0');

    return Container(
      padding:  EdgeInsets.all(isWeb == true?28: 16),
      decoration: BoxDecoration(
        color: isWeb == true ? Colors.white : const Color(0XFFF2F2F2),
        border: Border.all(
          width: 1,
          color: isWeb == true ? AppColors.thirdColor : const Color(0XFFF2F2F2),
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Payment details',
            style: appTextTheme.bodyMedium?.copyWith(
              color: AppColors.primary,
            ),
          ),
          verticalSpaceRegular,
          // Discount savings banner
          if (discountAmount > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                gradient: isMembershipDiscount
                    ? const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                            Color(0xff61007D),
                            Color(0xffB000E3),
                          ])
                    : null,
                color: isMembershipDiscount ? null : Colors.grey[300],
                borderRadius: BorderRadius.circular(5),
              ),
              child: Text(
                isMembershipDiscount
                    ? "You saved ₹${discountAmount.toStringAsFixed(0)} with BMT club! "
                    : "You saved ₹${discountAmount.toStringAsFixed(0)}! ",
                style: appTextTheme.titleSmall?.copyWith(
                    fontSize: 15,
                    decorationColor: const Color(0xFFF8AF3C),
                    color: isMembershipDiscount ? null : Colors.black87,
                    foreground: isMembershipDiscount
                        ? (Paint()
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
                            const Rect.fromLTWH(0.0, 0.0, 230.0, 50.0),
                          ))
                        : null),
              ),
            ),
          verticalSpaceRegular,
          Row(
            children: [
              SvgPicture.asset(SvgPaths.pay),
              horizontalSpaceSmall,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Payment mode",
                    style: appTextTheme.titleSmall
                        ?.copyWith(color: Colors.black, fontSize: 14),
                  ),
                  verticalSpaceTiny,
                  Row(
                    children: [
                      Text(
                        "Amazon pay wallet",
                        style: appTextTheme.headlineSmall?.copyWith(
                          color: const Color(0xff6A6A6A),
                        ),
                      ),
                      Text(
                        " | ",
                        style: appTextTheme.headlineSmall?.copyWith(
                          color: const Color(0xff6A6A6A),
                        ),
                      ),
                      Text(
                        "₹$totalAmount",
                        style: appTextTheme.headlineSmall?.copyWith(
                          color: const Color(0xff6A6A6A),
                        ),
                      ),
                    ],
                  ),
                ],
              )
            ],
          ),
          verticalSpaceRegular,
          const Divider(
            color: Color(0xff6A6A6A),
          ),
          verticalSpaceRegular,

          _PaymentBreakdownSection(
            isPackage: isPackage,
            bookingDetailsData: bookingDetailsData,
            packageData: packageData,
            totalAmount: totalAmount,
            isMembershipDiscount: isMembershipDiscount,
            isComeFromBookingDetailConfirmation:
                isComeFromBookingDetailConfirmation,
          ),
          verticalSpaceSmall,
        ],
      ),
    );
  }

  String _getPackageTotal(UserPackage? packageDetails) {
    if (packageDetails?.pricingBreakdown?.total != null) {
      return packageDetails!.pricingBreakdown!.total!.toString();
    } else if (packageDetails?.package?.startingPrice != null) {
      return packageDetails!.package!.startingPrice!.toString();
    } else {
      return '0';
    }
  }
}

class _PaymentBreakdownSection extends StatefulWidget {
  const _PaymentBreakdownSection({
    required this.isPackage,
    required this.bookingDetailsData,
    required this.packageData,
    required this.totalAmount,
    required this.isMembershipDiscount,
    required this.isComeFromBookingDetailConfirmation,
  });

  final bool isPackage;
  final BookingDetailsModel? bookingDetailsData;
  final UserPackage? packageData;
  final String totalAmount;
  final bool isMembershipDiscount;
  final bool isComeFromBookingDetailConfirmation;

  @override
  State<_PaymentBreakdownSection> createState() =>
      _PaymentBreakdownSectionState();
}

class _PaymentBreakdownSectionState extends State<_PaymentBreakdownSection> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          onTap: () {
            setState(() {
              _isExpanded = !_isExpanded;
            });
          },
          child: Row(
            children: [
              Row(
                children: [
                  SvgPicture.asset(
                    height: 16,
                    width: 16,
                    SvgPaths.rupeeIcon,
                    color: AppColors.thirdColor,
                  ),
                  horizontalSpaceSmall,
                  Text(
                    widget.isComeFromBookingDetailConfirmation
                        ? "To Pay" :'Grand total',
                    style: appTextTheme.bodySmall?.copyWith(
                      color: Colors.black,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Text(
                "₹${widget.totalAmount}",
                style: appTextTheme.bodySmall
        ?.copyWith(color: AppColors.secondary, fontSize: 16),
              ),
              horizontalSpaceTiny,
              Icon(
                _isExpanded
                    ? Icons.keyboard_arrow_up_rounded
                    : Icons.keyboard_arrow_down_rounded,
                size: 20,
                color: Colors.black54,
              )
            ],
          ),
        ),
        if (_isExpanded) ...[
          Column(
            children: [
              verticalSpaceRegular,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total of all tasks',
                    style: appTextTheme.bodySmall?.copyWith(
                      color: Colors.black,
                    ),
                  ),
                  Text(
                    widget.isPackage
                        ? '₹ ${widget.packageData?.pricingBreakdown?.subtotal?.toStringAsFixed(0) ?? '0'}'
                        : '₹ ${widget.bookingDetailsData?.pricingBreakdown?.subtotal?.toStringAsFixed(0) ?? '0'}',
                    style: appTextTheme.bodySmall?.copyWith(
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
              verticalSpaceSmall,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Taxes',
                    style: appTextTheme.bodySmall?.copyWith(
                      color: Colors.black,
                    ),
                  ),
                  Text(
                    widget.isPackage
                        ? '₹ ${widget.packageData?.pricingBreakdown?.taxes?.toStringAsFixed(0) ?? '0'}'
                        : '₹ ${widget.bookingDetailsData?.pricingBreakdown?.taxes?.toStringAsFixed(0) ?? '0'}',
                    style: appTextTheme.bodySmall?.copyWith(
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
              verticalSpaceSmall,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                      widget.isMembershipDiscount
                          ? 'BMT Club discount'
                          : 'General discount',
                      style: appTextTheme.titleSmall),
                  Text(
                      widget.isPackage
                          ? '- ₹ ${widget.packageData?.pricingBreakdown?.discountTotal?.toStringAsFixed(0) ?? '0'}'
                          : '- ₹ ${widget.bookingDetailsData?.pricingBreakdown?.discountTotal?.toStringAsFixed(0) ?? '0'}',
                      style: appTextTheme.titleSmall),
                ],
              ),
              verticalSpaceSmall,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('BMT Wallet Balance', style: appTextTheme.titleSmall),
                  Text(
                    widget.isPackage
                        ? (widget.packageData?.pricingBreakdown
                                        ?.walletDeduction !=
                                    null &&
                                widget.packageData!.pricingBreakdown!
                                        .walletDeduction! >
                                    0
                            ? '- ₹ ${widget.packageData!.pricingBreakdown!.walletDeduction!.toStringAsFixed(0)}'
                            : '₹ ${widget.packageData?.pricingBreakdown?.walletDeduction?.toStringAsFixed(0) ?? '0'}')
                        : (widget.bookingDetailsData?.pricingBreakdown?.walletDeduction !=
                                    null &&
                                widget.bookingDetailsData!.pricingBreakdown!.walletDeduction! >
                                    0
                            ? '- ₹ ${widget.bookingDetailsData!.pricingBreakdown!.walletDeduction!.toStringAsFixed(0)}'
                            : '₹ ${widget.bookingDetailsData?.pricingBreakdown?.walletDeduction?.toStringAsFixed(0) ?? '0'}'),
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
        ],
      ],
    );
  }
}

class BmtAssuranceWidget extends StatefulWidget {
  BmtAssuranceWidget(
      {this.isWeb = false,
      this.isComeFromBookingDetailConfirmation = false,
      this.data,
      this.packageData,
      this.isPackage = false,
      super.key});
  bool? isWeb;
  final bool isComeFromBookingDetailConfirmation;
  final BookingDetailsModel? data;
  final UserPackage? packageData;
  final bool isPackage;

  @override
  State<BmtAssuranceWidget> createState() => _BmtAssuranceWidgetState();
}

class _BmtAssuranceWidgetState extends State<BmtAssuranceWidget> {
  @override
  Widget build(BuildContext context) {
    return PaymentSectionWidget(
      isWeb: widget.isWeb,
      isComeFromBookingDetailConfirmation:
          widget.isComeFromBookingDetailConfirmation,
      bookingDetailsData: widget.data,
      packageData: widget.packageData,
      isPackage: widget.isPackage,
    );
  }
}

class CancellationBottomSheet {
  final BuildContext context;
  final VoidCallback? onReschedule;
  final int? bookingId;

  CancellationBottomSheet({
    required this.context,
    this.onReschedule,
    this.bookingId,
  });

  void show() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SymmetricPadding(
          vertical: 24,
          horizontal: 16,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Why?🥺',
                style: appTextTheme.titleMedium?.copyWith(
                  color: AppColors.primary,
                ),
              ),
              verticalSpaceMedium,
              Text(
                'You can reschedule this booking as well.',
                style: appTextTheme.titleSmall?.copyWith(
                  color: AppColors.primary,
                ),
              ),
              verticalSpaceRegular,
              Text(
                "However, if you prefer to cancel, you can.\nNo worries, there won't be any charge.'",
                style: appTextTheme.titleSmall?.copyWith(
                  color: AppColors.primary,
                ),
              ),
              verticalSpaceMedium,
              Text(
                'Our cancellation policy:',
                style: appTextTheme.titleSmall?.copyWith(
                  color: const Color(0xFF6A6A6A),
                ),
              ),
              Text(
                "You can cancel or reschedule for free if you do it more than 3 hours before the service or if a task man hasn't been assigned yet. If not, a fee will apply.",
                style: appTextTheme.headlineSmall?.copyWith(
                  color: const Color(0xFF6A6A6A),
                ),
              ),
              verticalSpaceRegular,
              GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                  showDialog(
                    context: context,
                    barrierColor: Colors.black54,
                    builder: (context) => const CancellationPolicyDialog(),
                  );
                },
                child: Text(
                  'Learn more',
                  style: appTextTheme.headlineSmall?.copyWith(
                    color: const Color(0xFF6A6A6A),
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
              verticalSpaceRegular,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        if (bookingId != null) {
                          CancelBottomSheet(
                            context: context,
                            bookingId: bookingId!,
                          ).show();
                        }
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: const BorderSide(color: Colors.red),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: Text(
                        'Cancel booking',
                        style: appTextTheme.displaySmall?.copyWith(
                            color: const Color(0xffD70015), fontSize: 16),
                      ),
                    ),
                  ),
                  horizontalSpaceSmall,
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        if (onReschedule != null) {
                          onReschedule!();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6A1B9A),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: Text(
                        'Reschedule',
                        style: appTextTheme.displaySmall
                            ?.copyWith(color: Colors.white, fontSize: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class RescheduleBottomSheet {
  final BuildContext context;

  RescheduleBottomSheet({
    required this.context,
  });

  void cancellationPolicy() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SymmetricPadding(
          child: Column(
            children: [
              Text(
                "Our cancellation policy",
                style: appTextTheme.titleMedium?.copyWith(
                  color: AppColors.primary,
                ),
              )
            ],
          ),
        );
      },
    );
  }
}

class CancelBottomSheet extends ConsumerStatefulWidget {
  final BuildContext context;
  final int bookingId;
  final VoidCallback? onBookingCanceled;

  const CancelBottomSheet({
    required this.context,
    required this.bookingId,
    this.onBookingCanceled,
    super.key,
  });

  @override
  ConsumerState<CancelBottomSheet> createState() => _CancelBottomSheetState();

  void show() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => this,
    );
  }
}

class _CancelBottomSheetState extends ConsumerState<CancelBottomSheet> {
  final ValueNotifier<bool> _isLoadingNotifier = ValueNotifier<bool>(false);

  @override
  void dispose() {
    _isLoadingNotifier.dispose();
    super.dispose();
  }

  Future<void> _cancelBooking() async {
    _isLoadingNotifier.value = true;

    try {
      final result = await ref.read(taskRepositoryProvider).cancelBookingApi(
            bookingId: widget.bookingId,
          );

      result.fold(
        (failure) {
          _showErrorMessage('Failed to cancel booking: ${failure.message}');
        },
        (success) {
          if (success.success == true) {
            _showSuccessMessage('Booking canceled successfully!');
            // Invalidate the provider to refresh booking data
            ref.invalidate(bookingConfirmedProvider(widget.bookingId));
            // Close the modal
            Navigator.of(context).pop();
            // Call the callback if provided after a small delay
            Future.delayed(const Duration(milliseconds: 100), () {
              widget.onBookingCanceled?.call();
            });
          } else {
            _showErrorMessage(success.message ?? 'Failed to cancel booking');
          }
        },
      );
    } catch (e) {
      _showErrorMessage('An error occurred: ${e.toString()}');
    } finally {
      _isLoadingNotifier.value = false;
    }
  }

  void _showErrorMessage(String message) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_LONG,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: Colors.red,
      textColor: Colors.white,
    );
  }

  void _showSuccessMessage(String message) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: Colors.green,
      textColor: Colors.white,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SymmetricPadding(
      vertical: 24,
      horizontal: 16,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Why?🥺',
            style: appTextTheme.titleMedium?.copyWith(
              color: AppColors.primary,
            ),
          ),
          verticalSpaceRegular,
          Text(
            'Our cancellation policy:',
            style: appTextTheme.titleSmall?.copyWith(
              color: const Color(0xFF6A6A6A),
            ),
          ),
          Text(
            "You can cancel or reschedule for free if you do it more than 3 hours before the service or if a task man hasn't been assigned yet. If not, a fee will apply.",
            style: appTextTheme.headlineSmall?.copyWith(
              color: const Color(0xFF6A6A6A),
            ),
          ),
          verticalSpaceRegular,
          GestureDetector(
            onTap: () {
              Navigator.pop(context);
              showDialog(
                context: context,
                barrierColor: Colors.black54,
                builder: (context) => const CancellationPolicyDialog(),
              );
            },
            child: Text(
              'Learn more',
              style: appTextTheme.headlineSmall?.copyWith(
                color: const Color(0xFF6A6A6A),
                decoration: TextDecoration.underline,
              ),
            ),
          ),
          verticalSpaceRegular,
          SizedBox(
            width: double.infinity,
            child: ValueListenableBuilder<bool>(
                valueListenable: _isLoadingNotifier,
                builder: (context, isLoading, _) {
                  return ElevatedButton(
                    onPressed: isLoading
                        ? null
                        : () async {
                            await _cancelBooking();
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      side: const BorderSide(color: Colors.red),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Colors.red,
                              strokeWidth: 2.0,
                            ),
                          )
                        : Text(
                            'Cancel booking',
                            style: appTextTheme.headlineSmall?.copyWith(
                              color: Colors.red,
                              fontSize: 16,
                            ),
                          ),
                  );
                }),
          ),
        ],
      ),
    );
  }
}

class SupportButtonsWidget extends StatelessWidget {
  const SupportButtonsWidget({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0XFFFF9800),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(vertical: 16.0),
            ),
            onPressed: () {
              // Add chat button functionality here
            },
            child: Text(
              'Chat with us now',
              style: appTextTheme.headlineSmall?.copyWith(color: Colors.white),
            ),
          ),
        ),
        verticalSpaceSmall,
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0XFFF2F2F2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(vertical: 16.0),
            ),
            onPressed: () {
              // Add WhatsApp support functionality here
            },
            child: Text(
              'Whatsapp our support',
              style: appTextTheme.headlineSmall
                  ?.copyWith(color: const Color(0xff6A6A6A)),
            ),
          ),
        ),
        verticalSpaceSmall,
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0XFFF2F2F2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(vertical: 16.0),
            ),
            onPressed: () {
              // Add call button functionality here
            },
            child: Text(
              'Call us at 1800 3000 5149',
              style: appTextTheme.headlineSmall
                  ?.copyWith(color: const Color(0xff6A6A6A)),
            ),
          ),
        ),
      ],
    );
  }
}

class PlanDetailsSection extends StatelessWidget {
  PlanDetailsSection({required this.service, required this.price, super.key});
  final String service;
  final String price;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: kIsWeb
          ? null
          : const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      decoration: BoxDecoration(
        color: kIsWeb ? Colors.white : const Color(0XFFF2F2F2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                kIsWeb
                    ? service ?? "Electrical / Plumbing / Gardening / Carpentry"
                    : price ?? "₹1100",
                style: appTextTheme.headlineSmall
                    ?.copyWith(color: Color(0xff6A6A6A)),
              ),
              Text(
                "Valid until 04 Jan 2024",
                style: appTextTheme.headlineSmall
                    ?.copyWith(color: Color(0xff6A6A6A)),
              ),
            ],
          ),
          verticalSpaceSmall,
          Row(
            children: List.generate(
              8,
              (index) => Flexible(
                child: Container(
                  height: 4,
                  margin: EdgeInsets.only(right: index == 8 - 1 ? 0 : 4),
                  decoration: BoxDecoration(
                    color:
                        index < 2 ? AppColors.primary : const Color(0xFFDFC9E4),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),
          ),
          verticalSpaceSmall,
          Text(
            "You've used 2 hours of service",
            style: appTextTheme.labelMedium?.copyWith(color: AppColors.primary),
          ),
        ],
      ),
    );
  }
}

class CancellationPolicyDialog extends StatefulWidget {
  const CancellationPolicyDialog({
    super.key,
  });

  @override
  State<CancellationPolicyDialog> createState() =>
      _CancellationPolicyDialogState();
}

class _CancellationPolicyDialogState extends State<CancellationPolicyDialog> {
  late DraggableScrollableController _dragController;

  @override
  void initState() {
    super.initState();
    _dragController = DraggableScrollableController();
  }

  @override
  void dispose() {
    _dragController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: DraggableScrollableSheet(
        initialChildSize: 0.72,
        minChildSize: 0.72,
        maxChildSize: 0.75,
        snap: false,
        snapSizes: const [0.72, 0.75],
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
              CancellationPolicyDialogDetails(
                scrollController: scrollController,
                dragController: _dragController,
              ),
            ],
          );
        },
      ),
    );
  }
}

class CancellationPolicyDialogDetails extends StatelessWidget {
  final ScrollController scrollController;
  final DraggableScrollableController dragController;

  const CancellationPolicyDialogDetails({
    super.key,
    required this.scrollController,
    required this.dragController,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          verticalSpaceMedium,
          Expanded(
            child: SingleChildScrollView(
              controller: scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    'Our cancellation policy',
                    style: appTextTheme.titleLarge?.copyWith(fontSize: 24),
                  ),
                  verticalSpaceMedium,
                  Text(
                    'We understand in some cases you may need to cancel or reschedule a Scheduled Task, please refer our Terms of Service for details of the Cancellation and Rescheduling Policy.',
                    style: appTextTheme.displaySmall
                        ?.copyWith(color: Colors.black),
                  ),

                  verticalSpaceRegular,

                  // Policy Table
                  policyTable(),
                  verticalSpaceRegular,
                  // Refunds Section
                  Text(
                    'Refunds',
                    style: appTextTheme.displaySmall?.copyWith(
                        color: AppColors.secondary,
                        fontWeight: FontWeight.w500),
                  ),
                  Text(
                    'A refund request shall be processed within 10 working days, after completion of verification and confirmation of approval of the refund as per our Refund Policy.',
                    style: appTextTheme.displaySmall
                        ?.copyWith(color: AppColors.secondary),
                  ),
                  verticalSpaceRegular,
                  // Warranty Section
                  Text(
                    'Warranty',
                    style: appTextTheme.displaySmall?.copyWith(
                        color: AppColors.secondary,
                        fontWeight: FontWeight.w500),
                  ),
                  Text(
                    'All services undertaken by BookMyTask which are covered in the Warranty Policy will carry a warranty period as may be specified by BookMyTask for the Services offered. Warranty is restricted to the labour service only and any materials or consumables used in the warranty will be chargeable.',
                    style: appTextTheme.displaySmall
                        ?.copyWith(color: AppColors.secondary),
                  ),
                  verticalSpaceRegular,
                ],
              ),
            ),
          ),
          SymmetricPadding.horizontal(
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text(
                'Got it!',
                style: appTextTheme.bodyMedium,
              ),
            ),
          ),
          verticalSpaceRegular,
        ],
      ),
    );
  }

  Widget policyTable() {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xffCACACA)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          _buildTableRow('Cancel or Reschedule Task', 'Charges',
              isHeader: true),
          _buildTableRow('3 Hours prior to the scheduled time', 'Free'),
          _buildTableRow('Taskman not assigned', 'Free'),
          _buildTableRow(
              'Within 3 Hours to the scheduled time', 'Upto INR 150'),
        ],
      ),
    );
  }

  Widget _buildTableRow(String left, String right, {bool isHeader = false}) {
    return Row(
      children: [
        Expanded(
          flex: 7,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Color(0xffCACACA)),
                right: BorderSide(color: Color(0xffCACACA)),
              ),
            ),
            child: Text(
              left,
              style: TextStyle(
                fontSize: isHeader ? 16 : 14,
                fontWeight: isHeader ? FontWeight.w500 : FontWeight.normal,
                color: const Color(0xff666666),
              ),
            ),
          ),
        ),
        Expanded(
          flex: 3,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Color(0xffE0E0E0)),
              ),
            ),
            child: Text(
              right,
              style: TextStyle(
                fontSize: isHeader ? 16 : 14,
                fontWeight: isHeader ? FontWeight.w500 : FontWeight.normal,
                color: const Color(0xff666666),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPolicyRow(String condition, String charge,
      {required bool showBorder}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: showBorder == false ? BorderRadius.circular(12) : null,
        border: showBorder
            ? const Border(
                bottom: BorderSide(color: AppColors.thirdColor, width: 1))
            : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              condition,
              style: appTextTheme.displaySmall
                  ?.copyWith(color: AppColors.secondary),
            ),
          ),
          Text(
            charge,
            style:
                appTextTheme.displaySmall?.copyWith(color: AppColors.secondary),
          ),
        ],
      ),
    );
  }
}

// Usage example:
// To show the dialog:
