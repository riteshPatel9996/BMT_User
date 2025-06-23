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
    this.isFromPackageDetail=false,
    required this.date,
    super.key});
  final int primaryTotal;
  final int primaryUsed;
  final String primaryUnit;
  final int? secondaryTotal;
  final int? secondaryUsed;
  final String? secondaryUnit;
  final bool? isFromPackageDetail;
  final DateTime date;

  @override
  State<ProgressIndicatorBar> createState() => _ProgressIndicatorBarState();
}

class _ProgressIndicatorBarState extends State<ProgressIndicatorBar> {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: List.generate(
            widget.primaryTotal,
                (index) => Flexible(
              child: Container(
                height: 4,
                margin:
                EdgeInsets.only(right: index == widget.primaryTotal - 1 ? 0 : 4),
                decoration: BoxDecoration(
                  color: index < widget.primaryUsed
                      ? AppColors.primary
                      : const Color(0xFFDFC9E4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
        ),
        verticalSpaceRegular,
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                "You've used ${widget.primaryUsed} ${widget.primaryUnit}  of service",
                style: appTextTheme.displaySmall?.copyWith(
                  color: AppColors.primary,
                  fontSize:  widget.isFromPackageDetail == true ? 18 :12

                ),
              ),
            ),
          widget.isFromPackageDetail==true ? const SizedBox.shrink():  Flexible(
              child: Text(
                "Valid until ${AppUtils.simpleFormatDateWithYear(widget.date)}",
                style: appTextTheme.displaySmall?.copyWith(
                  color: const Color(0xFF6A6A6A),
                ),
              ),
            ),
          ],
        ),
        if (widget.secondaryTotal != null) ...[
          verticalSpaceRegular,
          Row(
            children: List.generate(
              widget.secondaryTotal!,
                  (index) => Flexible(
                child: Container(
                  height: 4,
                  margin: EdgeInsets.only(
                      right: index == widget.secondaryTotal! - 1
                          ? 0
                          : 4),
                  decoration: BoxDecoration(
                    color: index < widget.secondaryUsed!
                        ? AppColors.primary
                        : const Color(0xFFDFC9E4),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),
          ),
          verticalSpaceRegular,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  "You've used ${widget.secondaryUsed} ${widget.secondaryUnit} of service",
                  style: appTextTheme.displaySmall?.copyWith(
                    color: AppColors.primary,
                    fontSize: widget.isFromPackageDetail == true ? 18:12
                  ),
                ),
              ),
            ],
          ),
          widget.isFromPackageDetail == true ? const SizedBox.shrink():  verticalSpaceRegular,
        ],
      ],
    );
  }
}
