import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/common_model_sheet.dart';
import 'package:bookmytask/feature/request_a_service/model/req_service_model.dart';
import 'package:bookmytask/feature/request_a_service/repository/req_service_repository.dart';
import 'package:bookmytask/feature/task/providers/booking_notifier.dart';
import 'package:bookmytask/feature/task/widgets/booking_confimation_section.dart';
import 'package:bookmytask/feature/user/model/address_model.dart';
import 'package:bookmytask/feature/user/repository/user_repository.dart';
import 'package:bookmytask/feature/profile/repository/profile_repository.dart';
import 'package:bookmytask/core/constants/prefs_keys.dart';
import 'package:bookmytask/core/provider/shared_prefs_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class RequestServiceWebModal extends ConsumerStatefulWidget {
  const RequestServiceWebModal({super.key});

  @override
  ConsumerState<RequestServiceWebModal> createState() => _RequestServiceWebModalState();
}

class _RequestServiceWebModalState extends ConsumerState<RequestServiceWebModal> {
  final _isLoading = ValueNotifier<bool>(false);
  final _messageController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      updatePersonalInfo();
    });
  }

  Future<void> updatePersonalInfo() async {
    final userId = ref.read(prefsProvider).getString(PrefKeys.userId);
    if (userId != null) {
      try {
        final userDetails = await ref.read(userRepositoryProvider).fetchUserDetails(userId);
        final addressDetails = await ref.read(profileRepositoryProvider).fetchAddress(userId);
        String? userName;
        String? userPhone;
        AddressModel? address;

        if (userDetails.isRight()) {
          final user = userDetails.fold((l) => null, (r) => r);
          userName = user?.name;
          userPhone = user?.phoneNumber;
        }

        if (addressDetails.isRight()) {
          final addresses = addressDetails.fold((l) => <AddressModel>[], (r) => r);
          address = addresses.isNotEmpty ? addresses.first : null;
        }
        ref.read(bookingProvider.notifier).updateNameAndPhoneNumber(userName ?? '', userPhone ?? '');
        if (address != null) {
          ref.read(bookingProvider.notifier).updateAddress(address);
        }
      } catch (e) {
        print('Error in updatePersonalInfo: $e');
      }
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);

    return CommonWebModalSheet(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.6,
          maxWidth:  MediaQuery.of(context).size.width * 0.5,
        ),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
              Text(
                'Request a service',
                style: appTextTheme.titleMedium?.copyWith(
                  fontSize: kIsWeb ? 20 : 20.sp,
                  color: AppColors.primary,
                ),
              ),
              verticalSpaceRegular,
              Container(
                width: double.infinity,
                height: 188,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                ),
                clipBehavior: Clip.antiAlias,
                child: Image.asset(
                  AppPaths.reqServiceBanner,
                  fit: BoxFit.cover,
                ),
              ),
              verticalSpaceRegular,
              Text(
                "Request a service",
                style: appTextTheme.titleMedium,
              ),
              verticalSpaceRegular,
              Text(
                "Tell us what you need done, our team of experts will find the perfect TaskMan for the job. Our team will contact you to verify everything before we lock in your booking.",
                style: appTextTheme.headlineSmall?.copyWith(color: AppColors.secondary),
              ),
              verticalSpaceMedium,
              TextField(
                controller: _messageController,
                maxLines: 6,
                decoration: InputDecoration(
                  hintText: 'Leave your message here',
                  hintStyle: const TextStyle(color: AppColors.thirdColor),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: AppColors.thirdColor),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: AppColors.primary),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
              ),
              verticalSpaceSmall,
              LayoutBuilder(
                builder: (context, constraints) {
                  return MediaQuery(
                    data: MediaQuery.of(context).copyWith(
                      size: Size(constraints.maxWidth, MediaQuery.of(context).size.height),
                    ),
                    child: const BookingConfirmationSection(
                      showSchedule: false,
                    ),
                  );
                },
              ),
              verticalSpaceLarge,
              SizedBox(
                width: double.infinity,
                child: ValueListenableBuilder<bool>(
                  valueListenable: _isLoading,
                  builder: (context, isLoading, child) {
                    return ElevatedButton(
                      onPressed: isLoading ? null : () => saveServiceRequest(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : Text(
                              "Request service",
                              style: appTextTheme.bodyMedium?.copyWith(
                                color: AppColors.buttonTextColor,
                              ),
                            ),
                    );
                  },
                ),
              ),
              verticalSpaceSmall,
              ],
            ),
          ),
        ),
      ),
    );
  }

  void saveServiceRequest() async {
    final bookingData = ref.read(bookingProvider);

    // Validate required fields
    if (bookingData.name == null || bookingData.name!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please provide your name"),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (bookingData.phoneNumber == null || bookingData.phoneNumber!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please provide your phone number"),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (bookingData.address == null || bookingData.address!.id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select an address"),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (_messageController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please provide a message description"),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    _isLoading.value = true;

    final requestModel = RequestServiceModel(
      messageDescription: _messageController.text.trim(),
      serviceRequestForName: bookingData.name,
      serviceRequestForPhone: bookingData.phoneNumber,
      addressId: bookingData.address!.id,
      softDelete: false,
    );

    final res = await ref.read(reqServiceRepositoryProvider).reqService(requestModel);

    res.fold(
      (l) {
        _isLoading.value = false;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error saving service request: ${l.message}"),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      },
      (r) {
        _isLoading.value = false;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Service request submitted successfully!"),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
        // Reset booking data after successful submission
        ref.read(bookingProvider.notifier).reset();
        Navigator.pop(context);
      },
    );
  }
}

