import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/widgets/symmetric_padding.dart';
import 'package:bookmytask/feature/request_a_service/repository/req_service_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/paths.dart';
import '../../core/constants/prefs_keys.dart';
import '../../core/provider/shared_prefs_provider.dart';
import '../../core/router/app_router.gr.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/text_theme.dart';
import '../../core/utility/design_utility.dart';
import '../task/widgets/booking_confimation_section.dart';
import '../task/widgets/cart_icon_with_count.dart';
import '../task/providers/booking_notifier.dart';
import '../user/repository/user_repository.dart';
import '../user/model/address_model.dart';
import '../profile/repository/profile_repository.dart';
import 'model/req_service_model.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

@RoutePage()
class RequestServicePage extends ConsumerStatefulWidget {
  const RequestServicePage({super.key});

  @override
  ConsumerState<RequestServicePage> createState() => _RequestServicePageState();
}

class _RequestServicePageState extends ConsumerState<RequestServicePage> {
  final _isLoading = ValueNotifier<bool>(false);
  final _messageController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Pre-populate booking provider with existing user data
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

        // Extract user details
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

        // Update bookingProvider with user details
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
    return Scaffold(
      body: SafeArea(
        child: SymmetricPadding(
          horizontal: 16,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      verticalSpaceTop,
                      Row(
                        children: [
                          Row(
                            children: [
                              InkWell(
                                  onTap: () {
                                    Navigator.pop(context);
                                  },
                                  child: const Icon(
                                    Icons.arrow_back_ios,
                                    size: 16,
                                  )),
                              Text(
                                'Request a service',
                                style: appTextTheme.titleSmall?.copyWith(
                                  fontSize: kIsWeb ? 16 : 16.sp,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          Row(
                            children: [
                              const CartIconWithCount(),
                              horizontalSpaceMedium,
                              InkWell(
                                onTap: () {
                                  context.router.push(BottomNavBarRoute(currentIndex: 2));
                                },
                                child: const Icon(
                                  Icons.person_outline,
                                  color: AppColors.secondary,
                                ),
                              ),
                            ],
                          ),
                        ],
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
                          )),
                      verticalSpaceRegular,
                      Text(
                        "Request a service",
                        style: appTextTheme.titleMedium,
                      ),
                      verticalSpaceRegular,
                      Text(
                        "Tell us what you need done, our team of experts will find the perfect TaskMan for the job. Our team will contact you to verify everything before we lock in your booking.",
                        style: appTextTheme.headlineSmall
                            ?.copyWith(color: AppColors.secondary),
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
                            borderSide: const BorderSide(color:  AppColors.thirdColor),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                                color: AppColors.primary), // your theme color
                          ),
                          contentPadding:
                              const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        ),
                      ),
                      verticalSpaceSmall,
                      const BookingConfirmationSection(
                        showSchedule: false,
                      ),
                      verticalSpaceLarge
                    ],
                  ),
                ),
              ),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                    onPressed: () => saveServiceRequest(), 
                    child: Text("Request service",style: appTextTheme.bodyMedium,)),
              ),
              verticalSpaceSmall,
            ],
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
