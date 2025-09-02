import 'package:bookmytask/core/widgets/common_model_sheet.dart';
import 'package:bookmytask/feature/task/models/addons_model.dart';
import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:bookmytask/feature/task/models/user_package.dart';
import 'package:bookmytask/feature/task/providers/fetch_booking_confirmed.dart';
import 'package:bookmytask/feature/task/repositories/task_repository.dart';
import 'package:bookmytask/feature/task/screens/cart_screen.dart';
import 'package:bookmytask/feature/task/service/task_service.dart';
import 'package:bookmytask/feature/task/widgets/add_task.dart';
import 'package:bookmytask/feature/service/screens/web_service_booking_page.dart';
import 'package:bookmytask/feature/profile/widgets/sub_widgets/select_category_service_sheet.dart';
import 'package:bookmytask/feature/user/model/user_model_api.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:responsive_framework/responsive_framework.dart';

final profileTaskServiceProvider = Provider.autoDispose<ProfileTaskService>((ref) {
  return ProfileTaskService(ref: ref);
});

class ProfileTaskService {
  final Ref ref;
  ProfileTaskService({required this.ref});

  /// Handles package renewal for both web and mobile
  Future<void> handleRenewPackage({
    required UserPackage userPackage,
    required BuildContext context,
    required ValueNotifier<bool> isLoadingNotifier,
  }) async {
    if (isLoadingNotifier.value) return;
    isLoadingNotifier.value = true;

    try {
      final packageType = userPackage.package?.packageType;
      final optionId = userPackage.selectedServiceOptionId;

      if (packageType == 'LINKED_TO_SERVICE' || packageType == 'DIRECT') {
        await _handleLinkedOrDirectPackageRenewal(
          userPackage: userPackage,
          optionId: optionId,
          context: context,
        );
      } else {
        await _handleMultiServicePackageRenewal(
          userPackage: userPackage,
          context: context,
        );
      }
    } catch (e) {
      isLoadingNotifier.value = false;
      debugPrint('Error in handleRenewPackage: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error renewing package: $e')),
        );
      }
    }
  }

  /// Handles booking now for active packages
  Future<void> handleBookNow({
    required UserPackage userPackage,
    required BuildContext context,
    required ValueNotifier<bool> isLoadingNotifier,
  }) async {
    if (isLoadingNotifier.value) return;
    isLoadingNotifier.value = true;

    try {
      final packageType = userPackage.package?.packageType;
      final optionId = userPackage.selectedServiceOptionId;
      final isDesktopView = ResponsiveBreakpoints.of(context).largerThan(TABLET);

      if (packageType == 'LINKED_TO_SERVICE' || packageType == 'DIRECT') {
        await _handleLinkedOrDirectPackageBooking(
          userPackage: userPackage,
          optionId: optionId,
          context: context,
        );
      } else {
        await _handleMultiServicePackageBooking(
          userPackage: userPackage,
          context: context,
          isDesktopView: isDesktopView,
        );
      }
    } catch (e) {
      isLoadingNotifier.value = false;
      debugPrint('Error in handleBookNow: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error booking service: $e')),
        );
      }
    }
  }

  /// Handles renewal for linked or direct packages
  Future<void> _handleLinkedOrDirectPackageRenewal({
    required UserPackage userPackage,
    required int? optionId,
    required BuildContext context,
  }) async {
    final result = await ref
        .read(taskRepositoryProvider)
        .fetchServiceById(userPackage.package!.serviceId!);

    result.fold((error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${error.message}')),
        );
      }
    }, (service) async {
      // Check if service has addons
      final hasAddons = !(await ref.read(taskServiceProvider).shouldSkipAddOnsStep(service));
      
      if (hasAddons) {
        final addons = await _showAddonsSheet(
          service: service,
          userPackage: userPackage,
          optionId: optionId,
          context: context,
          isPackageServiceBooking: false,
        );

        if (addons != null) {
          await _proceedWithRenewal(
            service: service,
            userPackage: userPackage,
            optionId: optionId,
            addons: addons,
            context: context,
          );
        }
      } else {
        await _proceedWithRenewal(
          service: service,
          userPackage: userPackage,
          optionId: optionId,
          addons: [],
          context: context,
        );
      }
    });
  }

  /// Handles renewal for multi-service packages
  Future<void> _handleMultiServicePackageRenewal({
    required UserPackage userPackage,
    required BuildContext context,
  }) async {
    final service = ServiceModel(
      id: userPackage.package!.id,
      name: userPackage.package!.name,
      type: "PACKAGE",
    );

    await ref.read(taskServiceProvider).updatePriceBreakdown(
      serviceId: service.id.toString(),
      optionId: null,
      isFromPackage: true,
      packageId: userPackage.package!.id,
      isPackageServiceBooking: false,
    );

    if (context.mounted) {
      if (kIsWeb) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => WebCartPage(
              isLoading: false,
              service: service,
              categoryId: userPackage.package!.categoryIds?.isNotEmpty == true
                  ? userPackage.package!.categoryIds!.first
                  : 1,
              isFromPackage: true,
              optionId: null,
              packageId: userPackage.package!.id,
              canEditAddons: false,
              packageBookingId: null,
              isPackageServiceBooking: false, userData: UserDetailsModel(),
            ),
          ),
        );
      } else {
        // Navigator.push(
        //   context,
        //   // MaterialPageRoute(
        //   //   builder: (context) => CartPage(
        //   //     service: service,
        //   //     selectedAddons: null,
        //   //     canEditAddons: false,
        //   //     packageId: userPackage.package!.id,
        //   //     isFromPackage: true,
        //   //     categoryId: userPackage.package!.categoryIds?.isNotEmpty == true
        //   //         ? userPackage.package!.categoryIds!.first
        //   //         : 1,
        //   //     packageBookingId: null,
        //   //     isPackageServiceBooking: false,
        //   //   ),
        //   // ),
        // );
      }
    }
  }

  /// Handles booking for linked or direct packages
  Future<void> _handleLinkedOrDirectPackageBooking({
    required UserPackage userPackage,
    required int? optionId,
    required BuildContext context,
  }) async {
    final result = await ref
        .read(taskRepositoryProvider)
        .fetchServiceById(userPackage.package!.serviceId!);

    result.fold((error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${error.message}')),
        );
      }
    }, (service) async {
      // Check if service has addons
      final hasAddons = !(await ref.read(taskServiceProvider).shouldSkipAddOnsStep(service));
      
      if (hasAddons) {
        final addons = await _showAddonsSheet(
          service: service,
          userPackage: userPackage,
          optionId: optionId,
          context: context,
          isPackageServiceBooking: true,
        );

        if (addons != null) {
          await _proceedWithBooking(
            service: service,
            userPackage: userPackage,
            optionId: optionId,
            addons: addons,
            context: context,
          );
        }
      } else {
        await _proceedWithBooking(
          service: service,
          userPackage: userPackage,
          optionId: optionId,
          addons: [],
          context: context,
        );
      }
    });
  }

  /// Handles booking for multi-service packages
  Future<void> _handleMultiServicePackageBooking({
    required UserPackage userPackage,
    required BuildContext context,
    required bool isDesktopView,
  }) async {
    if (isDesktopView) {
      showDialog(
        context: context,
        builder: (context) => SelectCategorySheet(
          categoriesId: userPackage.package!.categoryIds!,
          packageBookingId: userPackage.id ?? 0,
          packageId: userPackage.package?.id ?? 0,
        ),
      );
    } else {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) {
          return SelectCategorySheet(
            categoriesId: userPackage.package!.categoryIds!,
            packageBookingId: userPackage.id ?? 0,
            packageId: userPackage.package?.id ?? 0,
          );
        },
      );
    }
  }

  /// Shows addons sheet for both web and mobile
  Future<List<AddOnModel>?> _showAddonsSheet({
    required ServiceModel service,
    required UserPackage userPackage,
    required int? optionId,
    required BuildContext context,
    required bool isPackageServiceBooking,
  }) async {
    if (kIsWeb) {
      return await showDialog<List<AddOnModel>>(
        context: context,
        builder: (context) => CommonWebModalSheet(
          child: IntrinsicWidth(
            child: IntrinsicHeight(
              child: AddTaskModelSheet(
                service: service,
                isYourTaskList: false,
                categoryId: userPackage.package!.categoryIds?.isNotEmpty == true
                    ? userPackage.package!.categoryIds!.first
                    : 1,
                packageId: userPackage.package!.id,
                packageBookingId: isPackageServiceBooking ? userPackage.id : null,
                isPackageServiceBooking: isPackageServiceBooking,
                optionId: optionId,
              ),
            ),
          ),
        ),
      );
    } else {
      return await showModalBottomSheet<List<AddOnModel>>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) => AddTaskModelSheet(
          service: service,
          isYourTaskList: false,
          categoryId: userPackage.package!.categoryIds?.isNotEmpty == true
              ? userPackage.package!.categoryIds!.first
              : 1,
          packageId: userPackage.package!.id,
          packageBookingId: isPackageServiceBooking ? userPackage.id : null,
          isPackageServiceBooking: isPackageServiceBooking,
          optionId: optionId,
        ),
      );
    }
  }

  /// Proceeds with renewal after addons selection
  Future<void> _proceedWithRenewal({
    required ServiceModel service,
    required UserPackage userPackage,
    required int? optionId,
    required List<AddOnModel> addons,
    required BuildContext context,
  }) async {
    await ref.read(taskServiceProvider).updatePriceBreakdown(
      serviceId: service.id.toString(),
      optionId: optionId,
      isFromPackage: true,
      packageId: userPackage.package!.id,
      isPackageServiceBooking: false,
    );

    if (context.mounted) {
      if (kIsWeb) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => WebCartPage(
              isLoading: false,
              service: service,
              categoryId: userPackage.package!.categoryIds?.isNotEmpty == true
                  ? userPackage.package!.categoryIds!.first
                  : 1,
              isFromPackage: true,
              optionId: optionId,
              packageId: userPackage.package!.id,
              canEditAddons: false,
              packageBookingId: null,
              isPackageServiceBooking: false, userData: UserDetailsModel(),
            ),
          ),
        );
      } else {
        // Navigator.push(
        //   context,
        //   MaterialPageRoute(
        //     builder: (context) => CartPage(
        //       optionId: optionId,
        //       service: service,
        //       selectedAddons: addons,
        //       canEditAddons: true,
        //       packageId: userPackage.package!.id,
        //       isFromPackage: true,
        //       categoryId: userPackage.package!.categoryIds?.isNotEmpty == true
        //           ? userPackage.package!.categoryIds!.first
        //           : 1,
        //       packageBookingId: null,
        //       isPackageServiceBooking: false,
        //     ),
        //   ),
        // );
      }
    }
  }

  /// Proceeds with booking after addons selection
  Future<void> _proceedWithBooking({
    required ServiceModel service,
    required UserPackage userPackage,
    required int? optionId,
    required List<AddOnModel> addons,
    required BuildContext context,
  }) async {
    await ref.read(taskServiceProvider).updatePriceBreakdown(
      serviceId: service.id.toString(),
      optionId: optionId,
      isFromPackage: false,
      packageId: userPackage.package!.id,
      isPackageServiceBooking: true,
    );

    if (context.mounted) {
      if (kIsWeb) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => WebCartPage(
              isLoading: false,
              service: service,
              categoryId: userPackage.package!.categoryIds?.isNotEmpty == true
                  ? userPackage.package!.categoryIds!.first
                  : 1,
              isFromPackage: false,
              optionId: optionId,
              packageId: userPackage.package!.id,
              canEditAddons: true,
              packageBookingId: userPackage.id,
              isPackageServiceBooking: true, userData: UserDetailsModel(),
            ),
          ),
        );
      } else {
        // Navigator.push(
        //   context,
        //   MaterialPageRoute(
        //     builder: (context) => CartPage(
        //       optionId: optionId,
        //       service: service,
        //       selectedAddons: addons,
        //       canEditAddons: true,
        //       packageId: userPackage.package!.id,
        //       isFromPackage: false,
        //       categoryId: userPackage.package!.categoryIds?.isNotEmpty == true
        //           ? userPackage.package!.categoryIds!.first
        //           : 1,
        //       packageBookingId: userPackage.id,
        //       isPackageServiceBooking: true,
        //     ),
        //   ),
        // );
      }
    }
  }

  /// Refreshes package booking details
  Future<void> refreshPackageBookings(int packageBookingId) async {
    // First refresh the package booking details
    final packageBookingResult = await ref.refresh(
        fetchPackageBookingDetailProvider(packageBookingId).future);

    if (packageBookingResult.isNotEmpty) {
      final packageId = packageBookingResult.first.package?.id;
      if (packageId != null) {
        await ref.refresh(
            fetchAllServiceBookingProfileProvider(packageBookingId).future);
      }
    }
  }
}
