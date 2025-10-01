import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/cart/providers/fetch_cart_provider.dart';
import 'package:bookmytask/feature/cart/repository/cart_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_theme.dart';

class DeleteConfirmationDialog {
  static Future<bool?> show(
    BuildContext context, {
    required int serviceId,
    required String serviceName,
  }) async {
    return await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => _DeleteConfirmationDialogContent(
        serviceId: serviceId,
        serviceName: serviceName,
      ),
    );
  }

  static Future<bool?> showPackageDelete(
    BuildContext context, {
    required String packageName,
  }) async {
    return await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => _PackageDeleteConfirmationDialogContent(
        packageName: packageName,
      ),
    );
  }
}

class _DeleteConfirmationDialogContent extends ConsumerStatefulWidget {
  final int serviceId;
  final String serviceName;

  const _DeleteConfirmationDialogContent({
    required this.serviceId,
    required this.serviceName,
  });

  @override
  ConsumerState<_DeleteConfirmationDialogContent> createState() =>
      _DeleteConfirmationDialogContentState();
}

class _DeleteConfirmationDialogContentState
    extends ConsumerState<_DeleteConfirmationDialogContent> {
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
        borderRadius: BorderRadius.circular(12),
      ),
      title: Row(
        children: [
          const Icon(
            Icons.delete_outline,
            color: AppColors.primary,
          ),
          Text(
            'Remove Service',
            style: appTextTheme.titleMedium?.copyWith(
              color: AppColors.primary,
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Are you sure you want to remove this service from your cart?',
            style: appTextTheme.labelMedium?.copyWith(
              color: AppColors.secondary,
            ),
          ),
          verticalSpaceSmall,
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.primary),
            ),
            child: Center(
                child: Text(
              widget.serviceName,
              style: appTextTheme.titleSmall
                  ?.copyWith(color: AppColors.primary, fontSize: 14),
            )),
          ),
          verticalSpaceRegular,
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
                                .removeServiceFromCart(
                                    serviceId: widget.serviceId);
                            ref.invalidate(fetchCartProvider);
                            Navigator.of(context).pop();
                          } catch (e) {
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
                          )),
                  ),
                );
              }),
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
      actionsPadding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
    );
  }
}

class _PackageDeleteConfirmationDialogContent extends ConsumerStatefulWidget {
  final String packageName;

  const _PackageDeleteConfirmationDialogContent({
    required this.packageName,
  });

  @override
  ConsumerState<_PackageDeleteConfirmationDialogContent> createState() =>
      _PackageDeleteConfirmationDialogContentState();
}

class _PackageDeleteConfirmationDialogContentState
    extends ConsumerState<_PackageDeleteConfirmationDialogContent> {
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
        borderRadius: BorderRadius.circular(12),
      ),
      title: Row(
        children: [
          const Icon(
            Icons.delete_outline,
            color: AppColors.primary,
          ),
          Text(
            'Remove Package',
            style: appTextTheme.titleMedium?.copyWith(
              color: AppColors.primary,
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Are you sure you want to remove this package from your cart?',
            style: appTextTheme.labelMedium?.copyWith(
              color: AppColors.secondary,
            ),
          ),
          verticalSpaceSmall,
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.red),
            ),
            child: Center(
                child: Text(
              widget.packageName,
              style: appTextTheme.titleSmall
                  ?.copyWith(color: AppColors.primary, fontSize: 14),
            )),
          ),
          verticalSpaceRegular,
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
                            Navigator.of(context).pop();
                          } catch (e) {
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
                          )),
                  ),
                );
              }),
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
      actionsPadding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
    );
  }
}
