import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../../core/constants/paths.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/text_theme.dart';
import '../../../../../core/utility/design_utility.dart';
import '../../model/booking_detail_model.dart';
import '../../../task/models/user_package.dart';

class PaymentDetailsCard extends StatefulWidget {
  final BookingDetailsModel data;

  const PaymentDetailsCard({
    required this.data,
    super.key,
  });

  @override
  State<PaymentDetailsCard> createState() => _PaymentDetailsCardState();
}

class _PaymentDetailsCardState extends State<PaymentDetailsCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Payment details",
              style:
                  appTextTheme.bodyMedium?.copyWith(color: AppColors.primary),
            ),
            _buildDiscountBanner(),
          ],
        ),
        verticalSpaceRegular,
        _buildPaymentMode(),
        const Divider(),
        if (_isExpanded && widget.data.pricingBreakdown != null)
          _buildExpandedDetails(),
        _buildGrandTotal(),
      ],
    );
  }

  Widget _buildDiscountBanner() {
    if (widget.data.pricingBreakdown == null) return const SizedBox.shrink();

    final isMembershipDiscount = widget.data.pricingBreakdown!.items
            ?.any((item) => item.isMembershipDiscount == true) ??
        false;
    final discountAmount = isMembershipDiscount
        ? widget.data.pricingBreakdown!.totalMembershipDiscountAvailed
        : widget.data.pricingBreakdown!.totalNonMembershipDiscountAvailed;

    if (discountAmount == null || discountAmount <= 0) {
      return const SizedBox.shrink();
    }

    if (isMembershipDiscount) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xff61007D),
              Color(0xffB000E3),
            ],
          ),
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
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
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

  Widget _buildPaymentMode() {
    return Row(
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
            verticalSpaceSmall,
            Text(
              "Amazon pay wallet | ₹${widget.data.pricingBreakdown?.total ?? 0}",
              style: appTextTheme.headlineSmall?.copyWith(
                color: const Color(0xff6A6A6A),
              ),
            ),
          ],
        )
      ],
    );
  }

  Widget _buildExpandedDetails() {
    final breakdown = widget.data.pricingBreakdown!;
    final isMembershipDiscount =
        breakdown.items?.any((item) => item.isMembershipDiscount == true) ??
            false;

    return Column(
      children: [
        verticalSpaceRegular,
        _buildDetailRow('Total of all tasks',
            '₹ ${breakdown.subtotal?.toStringAsFixed(0) ?? '0'}'),
        verticalSpaceSmall,
        _buildDetailRow(
            'Taxes', '₹ ${breakdown.taxes?.toStringAsFixed(0) ?? '0'}'),
        verticalSpaceSmall,
        _buildDetailRow(
          isMembershipDiscount ? 'BMT Club discount' : 'General discount',
          '- ₹ ${(isMembershipDiscount ? breakdown.totalMembershipDiscountAvailed : breakdown.totalNonMembershipDiscountAvailed)?.toStringAsFixed(0) ?? '0'}',
        ),
        verticalSpaceSmall,
        _buildDetailRow(
          'BMT Wallet Balance',
          (breakdown.walletDeduction == null || breakdown.walletDeduction == 0)
              ? '₹ 0'
              : '- ₹ ${breakdown.walletDeduction!.toStringAsFixed(0)}',
        ),
        verticalSpaceSmall,
        const Divider(color: AppColors.secondary),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: appTextTheme.bodySmall?.copyWith(color: Colors.black),
        ),
        Text(
          value,
          style: appTextTheme.bodySmall?.copyWith(color: Colors.black),
        ),
      ],
    );
  }

  Widget _buildGrandTotal() {
    return InkWell(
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
            style: appTextTheme.titleSmall?.copyWith(color: Colors.black),
          ),
          const Spacer(),
          Text(
            "₹ ${widget.data.pricingBreakdown?.total ?? 0}",
            style: appTextTheme.titleSmall?.copyWith(color: Colors.black),
          ),
          horizontalSpaceTiny,
          InkWell(
            onTap: () {},
            child: const Icon(
              Icons.keyboard_arrow_down_sharp,
              color: AppColors.secondary,
            ),
          )
        ],
      ),
    );
  }
}

// New common widget for BookingDetailsModel with expandable features
class PaymentDetailsWidget extends StatefulWidget {
  final BookingDetailsModel? data;
  final UserPackage? packageData;
  final bool isPackage;

  const PaymentDetailsWidget({
    this.data,
    this.packageData,
    this.isPackage = false,
    super.key,
  });

  @override
  State<PaymentDetailsWidget> createState() => _PaymentDetailsWidgetState();
}

class _PaymentDetailsWidgetState extends State<PaymentDetailsWidget> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Payment details",
              style:
                  appTextTheme.bodyMedium?.copyWith(color: AppColors.primary),
            ),
            _buildDiscountBanner(),
          ],
        ),
        verticalSpaceRegular,
        _buildPaymentMode(),
        const Divider(),
        if (_isExpanded &&
            (widget.data?.pricingBreakdown != null ||
                widget.packageData?.pricingBreakdown != null))
          _buildExpandedDetails(),
        _buildGrandTotal(),
      ],
    );
  }

  Widget _buildDiscountBanner() {
    if (widget.isPackage) {
      if (widget.packageData?.pricingBreakdown?.discountTotal == null ||
          widget.packageData!.pricingBreakdown!.discountTotal! <= 0) {
        return const SizedBox.shrink();
      }

      final isMembershipDiscount = widget.packageData!.pricingBreakdown!.items
              ?.any((item) => item.isMembershipDiscount == true) ??
          false;

      if (isMembershipDiscount) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xff61007D),
                Color(0xffB000E3),
              ],
            ),
            borderRadius: BorderRadius.circular(5),
          ),
          child: Text(
            "You saved ₹${widget.packageData!.pricingBreakdown!.discountTotal!.toStringAsFixed(0)} with BMT club!",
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
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.grey[300],
            borderRadius: BorderRadius.circular(5),
          ),
          child: Text(
            "You saved ₹${widget.packageData!.pricingBreakdown!.discountTotal!.toStringAsFixed(0)}!",
            style: appTextTheme.titleSmall?.copyWith(
              fontSize: 12,
              color: Colors.black87,
            ),
          ),
        );
      }
    } else {
      if (widget.data?.pricingBreakdown?.discountTotal == null ||
          widget.data!.pricingBreakdown!.discountTotal! <= 0) {
        return const SizedBox.shrink();
      }

      final isMembershipDiscount = widget.data!.pricingBreakdown!.items
              ?.any((item) => item.isMembershipDiscount == true) ??
          false;

      if (isMembershipDiscount) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xff61007D),
                Color(0xffB000E3),
              ],
            ),
            borderRadius: BorderRadius.circular(5),
          ),
          child: Text(
            "You saved ₹${widget.data!.pricingBreakdown!.discountTotal!.toStringAsFixed(0)} with BMT club!",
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
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.grey[300],
            borderRadius: BorderRadius.circular(5),
          ),
          child: Text(
            "You saved ₹${widget.data!.pricingBreakdown!.discountTotal!.toStringAsFixed(0)}!",
            style: appTextTheme.titleSmall?.copyWith(
              fontSize: 12,
              color: Colors.black87,
            ),
          ),
        );
      }
    }
  }

  Widget _buildPaymentMode() {
    return Row(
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
            verticalSpaceSmall,
            Text(
              "Amazon pay wallet | ₹${_getTotal()}",
              style: appTextTheme.headlineSmall?.copyWith(
                color: const Color(0xff6A6A6A),
              ),
            ),
          ],
        )
      ],
    );
  }

  String _getTotal() {
    if (widget.isPackage) {
      return widget.packageData?.pricingBreakdown?.total?.toString() ?? '0';
    } else {
      return widget.data?.pricingBreakdown?.total?.toString() ?? '0';
    }
  }

  Widget _buildExpandedDetails() {
    if (widget.isPackage) {
      final breakdown = widget.packageData!.pricingBreakdown!;
      final isMembershipDiscount =
          breakdown.items?.any((item) => item.isMembershipDiscount == true) ??
              false;

      return Column(
        children: [
          verticalSpaceRegular,
          _buildDetailRow('Total of all tasks',
              '₹ ${breakdown.subtotal?.toStringAsFixed(0) ?? '0'}'),
          verticalSpaceSmall,
          _buildDetailRow(
              'Taxes', '₹ ${breakdown.taxes?.toStringAsFixed(0) ?? '0'}'),
          if (breakdown.discountTotal != null &&
              breakdown.discountTotal! > 0) ...[
            verticalSpaceSmall,
            _buildDetailRow(
              isMembershipDiscount ? 'BMT Club discount' : 'General discount',
              '- ₹ ${breakdown.discountTotal!.toStringAsFixed(0)}',
            ),
          ],
          if (breakdown.walletDeduction != null &&
              breakdown.walletDeduction! > 0) ...[
            verticalSpaceSmall,
            _buildDetailRow('BMT Wallet Balance',
                '- ₹ ${breakdown.walletDeduction!.toStringAsFixed(0)}'),
          ],
          verticalSpaceSmall,
          const Divider(color: AppColors.secondary),
        ],
      );
    } else {
      final breakdown = widget.data!.pricingBreakdown!;
      final isMembershipDiscount =
          breakdown.items?.any((item) => item.isMembershipDiscount == true) ??
              false;

      return Column(
        children: [
          verticalSpaceRegular,
          _buildDetailRow('Total of all tasks',
              '₹ ${breakdown.subtotal?.toStringAsFixed(0) ?? '0'}'),
          verticalSpaceSmall,
          _buildDetailRow(
              'Taxes', '₹ ${breakdown.taxes?.toStringAsFixed(0) ?? '0'}'),
          if (breakdown.discountTotal != null &&
              breakdown.discountTotal! > 0) ...[
            verticalSpaceSmall,
            _buildDetailRow(
              isMembershipDiscount ? 'BMT Club discount' : 'General discount',
              '- ₹ ${breakdown.discountTotal!.toStringAsFixed(0)}',
            ),
          ],
          if (breakdown.walletDeduction != null &&
              breakdown.walletDeduction! > 0) ...[
            verticalSpaceSmall,
            _buildDetailRow('BMT Wallet Balance',
                '- ₹ ${breakdown.walletDeduction!.toStringAsFixed(0)}'),
          ],
          verticalSpaceSmall,
          const Divider(color: AppColors.secondary),
        ],
      );
    }
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: appTextTheme.bodySmall?.copyWith(color: Colors.black),
        ),
        Text(
          value,
          style: appTextTheme.bodySmall?.copyWith(color: Colors.black),
        ),
      ],
    );
  }

  Widget _buildGrandTotal() {
    return InkWell(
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
            style: appTextTheme.titleSmall?.copyWith(color: Colors.black),
          ),
          const Spacer(),
          Text(
            "₹ ${_getTotal()}",
            style: appTextTheme.titleSmall?.copyWith(color: Colors.black),
          ),
          horizontalSpaceTiny,
          Icon(
            _isExpanded
                ? Icons.keyboard_arrow_up_sharp
                : Icons.keyboard_arrow_down_sharp,
            color: AppColors.secondary,
          ),
        ],
      ),
    );
  }
}
