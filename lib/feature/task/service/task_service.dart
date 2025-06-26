import 'package:bookmytask/core/widgets/common_model_sheet.dart';
import 'package:bookmytask/feature/profile/provider/fetch_address_provider.dart';
import 'package:bookmytask/feature/task/models/booking_model.dart';
import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:bookmytask/feature/task/models/service_price_breakdown.dart';
import 'package:bookmytask/feature/task/providers/booking_notifier.dart';
import 'package:bookmytask/feature/task/providers/fetch_addons_provider.dart';
import 'package:bookmytask/feature/task/providers/fetch_price_breakdown.dart';
import 'package:bookmytask/feature/task/providers/questionnaire_provider.dart';
import 'package:bookmytask/feature/task/providers/service_provider.dart';
import 'package:bookmytask/feature/task/repositories/task_repository.dart';
import 'package:bookmytask/feature/task/widgets/add_task.dart';
import 'package:bookmytask/feature/task/widgets/dynamic_questionnaire.dart';
import 'package:bookmytask/feature/user/provider/fetch_user_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../providers/fetch_booking_confirmed.dart';
import '../screens/cart_screen.dart';

final taskServiceProvider = Provider.autoDispose<TaskService>((ref) {
  return TaskService(ref: ref);
});

class TaskService {
  final Ref ref;
  TaskService({required this.ref});
  Future<void> addTask(
    bool isMobileDevice,
    bool isMobile,
    bool isTablet,
    ServiceModel service,
    int categoryId,
    BuildContext context,
    WidgetRef widgetRef, {
    int? packageId,
    int? packageBookingId,
    bool isPackageServiceBooking = false,
  }) async {
    // Use service-specific loading state
    if (service.id == null) {
      // Handle case where service ID is null
      return;
    }
    ref.read(serviceLoadingProvider.notifier).setLoading(service.id!, true);

    if (service.pricingType == "QUESTION_BASED" ||
        (service.type == "PACKAGE" &&
            service.packageSubtype == "LINKED_TO_SERVICE")) {
      ref.read(bookingProvider.notifier).reset();

      try {
        int serviceIdToUse = service.id!;
        String serviceNameToUse = service.name ?? '-';
        // If it's a package, fetch the actual service ID from the package
        if (service.type == "PACKAGE" &&
            service.packageSubtype == "LINKED_TO_SERVICE") {
          serviceIdToUse = await ref
              .read(fetchServiceIdForPackageProvider(service.id!).future);
        }

        ref.read(serviceLoadingProvider.notifier).setLoading(service.id!, false);
        if (kIsWeb && isMobile == false) {
          showDialog(
            context: context,
            builder: (context) => CommonWebModalSheet(
              child: IntrinsicWidth(
                child: IntrinsicHeight(
                  child: DynamicQuestionnaireWidget(
                    service: service,
                    categoryId: categoryId,
                    serviceName: serviceNameToUse,
                    serviceId: serviceIdToUse,
                    packageId: packageId,
                    packageBookingId: packageBookingId,
                    isPackageServiceBooking: isPackageServiceBooking,
                  ),
                ),
              ),
            ),
          );
        } else {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (context) => CommonBottomSheet(
              child: DynamicQuestionnaireWidget(
                service: service,
                categoryId: categoryId,
                serviceName: serviceNameToUse,
                serviceId: serviceIdToUse,
                packageId: packageId,
                packageBookingId: packageBookingId,
                isPackageServiceBooking: isPackageServiceBooking,
              ),
            ),
          );
        }
      } catch (e) {
        ref.read(serviceLoadingProvider.notifier).setLoading(service.id!, false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error loading package details: $e')),
        );
      }
    } else {
      final shouldSkip = await shouldSkipAddOnsStep(service);
      if (shouldSkip) {
        final isPackage = service.type == "PACKAGE";
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CartPage(
              service: service,
              selectedAddons: [],
              canEditAddons: false,
              packageId: packageId ?? (isPackage ? service.id : null),
              isFromPackage: isPackage,
              categoryId: categoryId,
              packageBookingId: packageBookingId,
              isPackageServiceBooking: isPackageServiceBooking,
              optionId: null,
            ),
          ),
        );
      } else {
        if (kIsWeb) {
          showDialog(
            context: context,
            builder: (context) => CommonWebModalSheet(
              child: IntrinsicWidth(
                child: IntrinsicHeight(
                  child: AddTaskModelSheet(
                    service: service,
                    isYourTaskList: false,
                    categoryId: categoryId,
                    packageId: packageId,
                    packageBookingId: packageBookingId,
                    isPackageServiceBooking: isPackageServiceBooking,
                  ),
                ),
              ),
            ),
          );
        } else {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (context) {
              return AddTaskModelSheet(
                service: service,
                isYourTaskList: false,
                categoryId: categoryId,
                packageId: packageId,
                packageBookingId: packageBookingId,
                isPackageServiceBooking: isPackageServiceBooking,
              );
            },
          );
        }
      }
      ref.read(serviceLoadingProvider.notifier).setLoading(service.id!, false);
    }
  }

  Future<bool> shouldSkipAddOnsStep(ServiceModel? service) async {
    try {
      final addOns = await ref.read(addOnsProvider(service?.id ?? 0).future);
      if (addOns.isEmpty) {
        return true;
      }
      return false;
    } catch (e) {
      return true;
    }
  }

  Future<BookingModel?> bookTask({
    required int categoryId,
    required int? serviceId,
    required int? optionId,
    required bool isFromPackage,
    required int? packageId,
    int? packageBookingId,
  }) async {
    final bookingData = ref.read(bookingProvider);
    final userDetails = ref.read(fetchCurrentUserProvider).value;
    final addresses = ref.read(addressProvider).value;

    if (!isFromPackage && bookingData.taskSchedule == null) {
      _showToast('Please select a date and time to schedule the task');
      return null;
    }
    if (bookingData.priceBreakdown == null) {
      _showToast('Price breakdown not available. Please try again.');
      return null;
    }

    final name = bookingData.name?.isNotEmpty == true
        ? bookingData.name
        : userDetails?.name;

    final phone = bookingData.phoneNumber?.isNotEmpty == true
        ? bookingData.phoneNumber
        : userDetails?.phoneNumber;

    final addressId = bookingData.address?.id ??
        (addresses != null && addresses.isNotEmpty ? addresses[0].id : null);

    final booking = BookingModel(
        categoryId: categoryId,
        serviceId: serviceId,
        addressId: addressId,
        scheduleSlot: bookingData.taskSchedule,
        note: bookingData.notes,
        name: name,
        phone: phone,
        pricingBreakdown: bookingData.priceBreakdown!,
        questionOptionId: optionId,
        packageBookingId: packageBookingId,
        packageId: packageId);

    try {
      if (isFromPackage && packageId != null) {
        // For packages, call bookPackageApi
        final result = await ref.read(taskRepositoryProvider).bookPackageApi(
              packageId: packageId,
              selectedServiceOptionId: optionId,
              pricingBreakdown: bookingData.priceBreakdown!,
            );

        return result.fold(
          (failure) {
            ref.invalidate(fetchAllServiceBookingProvider);
            _showToast('Package booking failed: ${failure.message}');
            return null;
          },
          (bookingId) {
            ref.read(bookingProvider.notifier).reset();
            // Return a BookingModel with just the ID for package bookings
            return BookingModel(
              id: bookingId,
              pricingBreakdown: bookingData.priceBreakdown!,
            );
          },
        );
      } else {
        // For regular services, call addBookingApi
        final result = await ref
            .read(taskRepositoryProvider)
            .addBookingApi(booking: booking);

        return result.fold(
          (failure) {
            ref.invalidate(fetchAllServiceBookingProvider);
            _showToast('Booking failed: ${failure.message}');
            return null;
          },
          (booking) {
            ref.read(bookingProvider.notifier).reset();
            return booking;
          },
        );
      }
    } catch (e) {
      _showToast('An error occurred: $e');
      return null;
    }
  }

  Future<void> updatePriceBreakdown({
    required String? serviceId,
    required int? optionId,
    required bool isFromPackage,
    required bool isPackageServiceBooking,
    required int? packageId,
  }) async {
    try {
      final bookingData = ref.read(bookingProvider);
      final addonIds = bookingData.addons.map((a) => a.id.toString()).toList();

      BreakDownPrice breakdown;
      if (isFromPackage && packageId != null) {
        breakdown = await ref.read(breakdownPriceProvider((
          serviceId ?? '',
          addonIds.isEmpty ? [] : addonIds,
          optionId?.toString(),
          "PACKAGE",
          packageId.toString()
        )).future);
      } else if (isPackageServiceBooking == true) {
        breakdown = await ref.read(breakdownPriceProvider((
          serviceId ?? '',
          addonIds.isEmpty ? [] : addonIds,
          optionId?.toString(),
          "PACKAGE_BOOKING",
          packageId.toString()
        )).future);
      } else {
        breakdown = await ref.read(breakdownPriceProvider((
          serviceId ?? '',
          addonIds.isEmpty ? [] : addonIds,
          optionId?.toString(),
          "SERVICE",
          null
        )).future);
      }

      ref.read(bookingProvider.notifier).updatePriceBreakdown(breakdown);
      return;
    } catch (e) {
      _showToast('Error updating price breakdown: $e');
      print('Error updating price breakdown: $e');
      return;
    }
  }

  void _showToast(String message) {
    Fluttertoast.showToast(
        msg: message,
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        timeInSecForIosWeb: 1,
        backgroundColor: Colors.red,
        textColor: Colors.white,
        fontSize: 16.0);
  }
}
