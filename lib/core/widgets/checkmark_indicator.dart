import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CheckmarkIndicator extends StatelessWidget {
  final bool standardInclusion;
  final bool clubInclusion;
  final bool enterpriseInclusion;
  final String? standardNote;
  final String? clubNote;
  final String? enterpriseNote;

  const CheckmarkIndicator({
    super.key, 
    this.standardInclusion = false,
    this.clubInclusion = false,
    this.enterpriseInclusion = false,
    this.standardNote,
    this.clubNote,
    this.enterpriseNote,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        horizontalSpaceRegular,
        standardInclusion 
            ? serviceProvidedIcon(note: standardNote) 
            : serviceNotProvidedIcon(note: standardNote),
        inBtwner(),
        clubInclusion 
            ? serviceProvidedIcon(note: clubNote) 
            : serviceNotProvidedIcon(note: clubNote),
        inBtwner(),
        enterpriseInclusion 
            ? serviceProvidedIcon(note: enterpriseNote) 
            : serviceNotProvidedIcon(note: enterpriseNote),
        horizontalSpaceRegular,
      ],
    );
  }

  Container inBtwner() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      width: 2,
      height: 12,
      color: Colors.grey[300],
    );
  }

  Widget serviceNotProvidedIcon({String? note}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.close, color: AppColors.blackColor2, size: 20),
        if (note != null && note.isNotEmpty) ...[
          verticalSpaceTiny,
          SizedBox(
            width: 60,
            child: Text(
              note,
              style: appTextTheme.displaySmall?.copyWith(
                fontSize: kIsWeb ? 10 : 10.sp,
                color: AppColors.secondary,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ],
    );
  }

  Widget serviceProvidedIcon({String? note}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.check, color: AppColors.primary, size: 20),
        if (note != null && note.isNotEmpty) ...[
          verticalSpaceTiny,
          SizedBox(
            width: 60,
            child: Text(
              note,
              style: appTextTheme.displaySmall?.copyWith(
                fontSize: kIsWeb ? 10 : 10.sp,
                color: AppColors.secondary,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ],
    );
  }
}
