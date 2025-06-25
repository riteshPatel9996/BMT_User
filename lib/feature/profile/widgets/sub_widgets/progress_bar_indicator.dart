import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/app_utiles.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:flutter/material.dart';

class ProgressIndicatorBar extends StatefulWidget {
  const ProgressIndicatorBar({
    required this.primaryTotal,
    required this.primaryUsed,
    required this.primaryUnit,
    this.secondaryTotal,
    this.secondaryUsed,
    this.secondaryUnit,
    this.isFromPackageDetail = false,
    required this.date,
    this.isDesktop = false,
    super.key
  });
  
  final int primaryTotal;
  final int primaryUsed;
  final String primaryUnit;
  final int? secondaryTotal;
  final int? secondaryUsed;
  final String? secondaryUnit;
  final bool? isFromPackageDetail;
  final DateTime date;
  final bool? isDesktop;

  @override
  State<ProgressIndicatorBar> createState() => _ProgressIndicatorBarState();
}

class _ProgressIndicatorBarState extends State<ProgressIndicatorBar> {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildProgressBar(widget.primaryTotal, widget.primaryUsed),
        verticalSpaceRegular,
        _buildPrimaryUsageInfo(),
        if (widget.secondaryTotal != null) ...[
          verticalSpaceRegular,
          _buildProgressBar(widget.secondaryTotal!, widget.secondaryUsed!),
          verticalSpaceRegular,
          _buildSecondaryUsageInfo(),
          if (widget.isFromPackageDetail != true) verticalSpaceRegular,
        ],
      ],
    );
  }

  Widget _buildProgressBar(int total, int used) {
    return Row(
      children: List.generate(
        total,
        (index) => Flexible(
          child: Container(
            height: widget.isDesktop == true ? 8 : 4,
            margin: EdgeInsets.only(right: index == total - 1 ? 0 : 1),
            decoration: BoxDecoration(
              color: index < used ? AppColors.primary : const Color(0xFFDFC9E4),
              borderRadius: BorderRadius.only(
                topLeft: index == 0 ? const Radius.circular(4) : Radius.zero,
                bottomLeft: index == 0 ? const Radius.circular(4) : Radius.zero,
                topRight: index == total - 1 ? const Radius.circular(4) : Radius.zero,
                bottomRight: index == total - 1 ? const Radius.circular(4) : Radius.zero,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPrimaryUsageInfo() {
    final double fontSize = widget.isDesktop == true ? 18.0 : 
                    widget.isFromPackageDetail == true ? 18.0 : 12.0;
                    
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            "You've used ${widget.primaryUsed} ${widget.primaryUnit} of service",
            style: appTextTheme.displaySmall?.copyWith(
              color: AppColors.primary,
              fontSize: fontSize,
            ),
          ),
        ),
        _buildValidityText(),
      ],
    );
  }

  Widget _buildValidityText() {
    if (widget.isDesktop == true) return const SizedBox.shrink();
    if (widget.isFromPackageDetail == true) return const SizedBox.shrink();
    
    return Flexible(
      child: Text(
        "Valid until ${AppUtils.simpleFormatDateWithYear(widget.date)}",
        style: appTextTheme.displaySmall?.copyWith(
          color: const Color(0xFF6A6A6A),
        ),
      ),
    );
  }

  Widget _buildSecondaryUsageInfo() {
    final double fontSize = widget.isDesktop == true ? 18.0 : 
                    widget.isFromPackageDetail == true ? 18.0 : 12.0;
                    
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            "You've used ${widget.secondaryUsed} ${widget.secondaryUnit} of service",
            style: appTextTheme.displaySmall?.copyWith(
              color: AppColors.primary,
              fontSize: fontSize,
            ),
          ),
        ),
      ],
    );
  }
}
