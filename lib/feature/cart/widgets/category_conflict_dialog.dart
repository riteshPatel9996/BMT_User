import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/widgets/common_model_sheet.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utility/design_utility.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CategoryConflictDialog extends ConsumerStatefulWidget {
  final String currentCategoryName;
  final String newCategoryName;
  final String? conflictType;

  const CategoryConflictDialog({
    super.key,
    required this.currentCategoryName,
    required this.newCategoryName,
    this.conflictType,
  });

  static Future<bool?> show(
    BuildContext context, {
    required String currentCategoryName,
    required String newCategoryName,
    String? conflictType, // Optional conflict type parameter
  }) {
    if (kIsWeb) {
      return showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          final screenWidth = MediaQuery.of(context).size.width;
          return CommonWebModalSheet(
            child: SizedBox(
              width: screenWidth * 0.4,
              child: _CategoryConflictContent(
                currentCategoryName: currentCategoryName,
                newCategoryName: newCategoryName,
                conflictType: conflictType,
              ),
            ),
          );
        },
      );
    }
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) => CategoryConflictDialog(
        currentCategoryName: currentCategoryName,
        newCategoryName: newCategoryName,
        conflictType: conflictType,
      ),
    );
  }

  @override
  ConsumerState<CategoryConflictDialog> createState() =>
      _CategoryConflictDialogState();
}

class _CategoryConflictDialogState
    extends ConsumerState<CategoryConflictDialog> {
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      title: Text(
        'Replace cart items',
        style: appTextTheme.titleMedium?.copyWith(
          color: AppColors.primary,
        ),
      ),
      content: SizedBox(
        width: kIsWeb ? screenWidth * 0.4 : null,
        child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: _getConflictMessage(),
                  style: appTextTheme.labelMedium?.copyWith(
                    color: AppColors.secondary,
                  ),
                ),
                TextSpan(
                  text:
                      ' ${_getCurrentTypeDisplayName()} - ${widget.currentCategoryName} ',
                  style: appTextTheme.labelMedium?.copyWith(
                    color: AppColors.primary,
                  ),
                ),
                TextSpan(
                  text: _getReplacementMessage(),
                  style: appTextTheme.labelMedium?.copyWith(
                    color: AppColors.secondary,
                  ),
                ),
                TextSpan(
                  text:
                      ' ${_getNewTypeDisplayName()} - ${widget.newCategoryName} ',
                  style: appTextTheme.labelMedium?.copyWith(
                    color: AppColors.primary,
                  ),
                ),
                TextSpan(
                  text: 'instead?',
                  style: appTextTheme.labelMedium?.copyWith(
                    color: AppColors.secondary,
                  ),
                ),
              ],
            ),
          ),
          verticalSpaceMedium,
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.red),
            ),
            child: Center(
                child: Text(
              widget.currentCategoryName,
              style: appTextTheme.titleSmall
                  ?.copyWith(color: AppColors.primary, fontSize: kIsWeb ? 14 : 14.sp),
            )),
          ),
          Center(child: SvgPicture.asset(SvgPaths.swapIcon)),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: const Color(0xffF2F2F2),
            ),
            child: Center(
                child: Text(
              widget.newCategoryName,
              style: appTextTheme.titleSmall
                  ?.copyWith(color: AppColors.primary, fontSize: kIsWeb ? 14 : 14.sp),
            )),
          ),
          verticalSpaceMedium,
          InkWell(
            onTap: () {
              Navigator.of(context).pop(true);
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.primary),
              ),
              child: Center(
                child: Text(
                  "Remove",
                  style: appTextTheme.labelMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w500),
                ),
              ),
            ),
          ),
          verticalSpaceSmall,
          InkWell(
            onTap: () {
              Navigator.of(context).pop();
            },
            child: Center(
                child: Text(
              "Cancel",
              style: appTextTheme.labelMedium?.copyWith(
                  decoration: TextDecoration.underline,
                  color: Colors.red,
                  fontWeight: FontWeight.w500),
            )),
          ),
        ],
        ),
      ),
    );
  }

  String _getConflictMessage() {
    switch (widget.conflictType) {
      case 'package_service_conflict':
        return 'Looks like your list is full of';
      case 'service_package_conflict':
        return 'Looks like your list is full of';
      case 'package_package_conflict':
        return 'Looks like your list is full of';
      default:
        return 'Looks like your list is full of';
    }
  }

  String _getReplacementMessage() {
    switch (widget.conflictType) {
      case 'package_service_conflict':
        return 'package tasks. Want to swap them out for';
      case 'service_package_conflict':
        return 'service tasks. Want to swap them out for';
      case 'package_package_conflict':
        return 'package tasks. Want to swap them out for';
      default:
        return 'service tasks. Want to swap them out for';
    }
  }

  String _getCurrentTypeDisplayName() {
    switch (widget.conflictType) {
      case 'package_service_conflict':
        return 'Package'; // Cart has package, trying to add service
      case 'service_package_conflict':
        return 'Service'; // Cart has services, trying to add package
      case 'package_package_conflict':
        return 'Package'; // Cart has package, trying to add another package
      default:
        return 'Service'; // Default to service for category conflicts
    }
  }

  String _getNewTypeDisplayName() {
    switch (widget.conflictType) {
      case 'package_service_conflict':
        return 'Service'; // Cart has package, trying to add service
      case 'service_package_conflict':
        return 'Package'; // Cart has services, trying to add package
      case 'package_package_conflict':
        return 'Package'; // Cart has package, trying to add another package
      default:
        return 'Service'; // Default to service for category conflicts
    }
  }
}

class _CategoryConflictContent extends StatelessWidget {
  final String currentCategoryName;
  final String newCategoryName;
  final String? conflictType;

  const _CategoryConflictContent({
    required this.currentCategoryName,
    required this.newCategoryName,
    this.conflictType,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Replace cart items',
          style: appTextTheme.titleMedium?.copyWith(
            color: AppColors.primary,
          ),
        ),
        verticalSpaceMedium,
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: _getConflictMessage(),
                style: appTextTheme.labelMedium?.copyWith(
                  color: AppColors.secondary,
                ),
              ),
              TextSpan(
                text: ' ${_getCurrentTypeDisplayName()} - $currentCategoryName ',
                style: appTextTheme.labelMedium?.copyWith(
                  color: AppColors.primary,
                ),
              ),
              TextSpan(
                text: _getReplacementMessage(),
                style: appTextTheme.labelMedium?.copyWith(
                  color: AppColors.secondary,
                ),
              ),
              TextSpan(
                text: ' ${_getNewTypeDisplayName()} - $newCategoryName ',
                style: appTextTheme.labelMedium?.copyWith(
                  color: AppColors.primary,
                ),
              ),
              TextSpan(
                text: 'instead?',
                style: appTextTheme.labelMedium?.copyWith(
                  color: AppColors.secondary,
                ),
              ),
            ],
          ),
        ),
        verticalSpaceMedium,
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.red),
          ),
          child: Center(
            child: Text(
              currentCategoryName,
              style: appTextTheme.titleSmall?.copyWith(
                color: AppColors.primary,
                fontSize: 14,
              ),
            ),
          ),
        ),
        Center(child: SvgPicture.asset(SvgPaths.swapIcon)),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: const Color(0xffF2F2F2),
          ),
          child: Center(
            child: Text(
              newCategoryName,
              style: appTextTheme.titleSmall?.copyWith(
                color: AppColors.primary,
                fontSize: 14,
              ),
            ),
          ),
        ),
        verticalSpaceMedium,
        InkWell(
          onTap: () {
            Navigator.of(context).pop(true);
          },
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.primary),
            ),
            child: Center(
              child: Text(
                "Remove",
                style: appTextTheme.labelMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
        verticalSpaceSmall,
        InkWell(
          onTap: () {
            Navigator.of(context).pop();
          },
          child: Center(
            child: Text(
              "Cancel",
              style: appTextTheme.labelMedium?.copyWith(
                decoration: TextDecoration.underline,
                color: Colors.red,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ],
    );
  }

  String _getConflictMessage() {
    switch (conflictType) {
      case 'package_service_conflict':
      case 'service_package_conflict':
      case 'package_package_conflict':
      default:
        return 'Looks like your list is full of';
    }
  }

  String _getReplacementMessage() {
    switch (conflictType) {
      case 'package_service_conflict':
        return 'package tasks. Want to swap them out for';
      case 'service_package_conflict':
        return 'service tasks. Want to swap them out for';
      case 'package_package_conflict':
        return 'package tasks. Want to swap them out for';
      default:
        return 'service tasks. Want to swap them out for';
    }
  }

  String _getCurrentTypeDisplayName() {
    switch (conflictType) {
      case 'package_service_conflict':
        return 'Package';
      case 'service_package_conflict':
        return 'Service';
      case 'package_package_conflict':
        return 'Package';
      default:
        return 'Service';
    }
  }

  String _getNewTypeDisplayName() {
    switch (conflictType) {
      case 'package_service_conflict':
        return 'Service';
      case 'service_package_conflict':
        return 'Package';
      case 'package_package_conflict':
        return 'Package';
      default:
        return 'Service';
    }
  }
}
