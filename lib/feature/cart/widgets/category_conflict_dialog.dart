import 'package:bookmytask/core/constants/paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utility/design_utility.dart';
import '../providers/fetch_cart_provider.dart';
import '../repository/cart_repository.dart';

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
  final ValueNotifier<bool> isLoading = ValueNotifier<bool>(false);

  @override
  void dispose() {
    isLoading.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
      content: Column(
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
                  ?.copyWith(color: AppColors.primary, fontSize: 14),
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
                  ?.copyWith(color: AppColors.primary, fontSize: 14),
            )),
          ),
          verticalSpaceMedium,
          ValueListenableBuilder<bool>(
            valueListenable: isLoading,
            builder: (context, isCurrentlyLoading, child) {
              return InkWell(
                onTap: isCurrentlyLoading
                    ? null
                    : () async {
                        isLoading.value = true;
                        try {
                          await ref
                              .read(cartRepositoryProvider)
                              .removeAllServiceFromCart();
                          ref.invalidate(fetchCartProvider);
                          Navigator.of(context).pop(true);
                        } catch (e) {
                          // Handle error if needed
                          isLoading.value = false;
                        }
                      },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.primary),
                  ),
                  child: isCurrentlyLoading
                      ? const Center(
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          ),
                        )
                      : Center(
                          child: Text(
                            "Remove",
                            style: appTextTheme.labelMedium?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w500),
                          ),
                        ),
                ),
              );
            },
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
