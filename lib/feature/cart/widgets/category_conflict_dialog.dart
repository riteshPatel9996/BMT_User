import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_theme.dart';
import 'package:responsive_framework/responsive_framework.dart';

class CategoryConflictDialog extends ConsumerWidget {
  final String currentCategoryName;
  final String newCategoryName;
  final VoidCallback? onReplace;
  final VoidCallback? onCancel;

  const CategoryConflictDialog({
    super.key,
    required this.currentCategoryName,
    required this.newCategoryName,
    this.onReplace,
    this.onCancel,
  });

  static Future<bool?> show(
    BuildContext context, {
    required String currentCategoryName,
    required String newCategoryName,
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) => CategoryConflictDialog(
        currentCategoryName: currentCategoryName,
        newCategoryName: newCategoryName,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDesktopView =
    ResponsiveBreakpoints.of(context).largerThan(TABLET);

    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      title: Text(
        'Replace Cart Items',
        style: appTextTheme.titleMedium?.copyWith(
          color: AppColors.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Your cart contains services from',
            style: appTextTheme.bodyMedium?.copyWith(
              color: AppColors.secondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '"$currentCategoryName"',
            style: appTextTheme.bodyMedium?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Do you want to discard the current selection and add services from',
            style: appTextTheme.bodyMedium?.copyWith(
              color: AppColors.secondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '"$newCategoryName"?',
            style: appTextTheme.bodyMedium?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            onCancel?.call();
            Navigator.of(context).pop(false);
          },
          child: Text(
            'Cancel',
            style: appTextTheme.bodyMedium?.copyWith(
              color: AppColors.secondary,
            ),
          ),
        ),
        ElevatedButton(
          onPressed: () {
            onReplace?.call();
            Navigator.of(context).pop(true);
          },
          style: ElevatedButton.styleFrom(
            padding: EdgeInsets.symmetric(horizontal:isDesktopView ? 16: 8,vertical: isDesktopView  ?16 :0),
            backgroundColor: AppColors.primary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: Text(
            'Replace',
            style: appTextTheme.bodyMedium?.copyWith(
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
} 