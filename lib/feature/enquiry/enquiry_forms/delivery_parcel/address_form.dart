import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/validation%20copy/validation.dart';
import 'package:bookmytask/core/widgets/common_model_sheet.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/widgets/stepper_progress_widget.dart';
import 'package:bookmytask/feature/enquiry/service_enquiry_request.dart';
import 'package:bookmytask/feature/task/widgets/sub_widget/saved_address_task_widget.dart';
import 'package:bookmytask/feature/user/model/address_model.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:responsive_framework/responsive_framework.dart';

class AddressTypeForm extends HookWidget {
  const AddressTypeForm({
    super.key,
    required this.addressPoint,
    required this.label,
    required this.onProceed,
    required this.currentStep,
    required this.totalSteps,
  });

  final AddressPoint? addressPoint;
  final String label;
  final Function(AddressPoint) onProceed;
  final int currentStep;
  final int totalSteps;

  static final formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final nameController =
        useTextEditingController(text: addressPoint?.contactName);
    final phoneController =
        useTextEditingController(text: addressPoint?.contactNumber);

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xfff2f2f2).withOpacity(0.5),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: appTextTheme.titleMedium?.copyWith(
                    color: AppColors.primary,
                    fontSize: kIsWeb ? 22 : 22.sp,
                  ),
                  maxLines: 5,
                ),
                verticalSpaceRegular,
                TextFormField(
                  controller: nameController,
                  validator: (value) {
                    if (value?.length != null && value!.length < 3) {
                      return 'Please enter valid name';
                    }
                    return null;
                  },
                  decoration: InputDecoration(
                    hintText: 'Name',
                    filled: true,
                    fillColor: Colors.white,
                    hintStyle: TextStyle(
                      color: AppColors.thirdColor,
                      fontSize: kIsWeb ? 16 : 16.sp,
                    ),
                    prefixIcon: const Icon(
                      Icons.person,
                      color: AppColors.thirdColor,
                    ),
                    suffixIcon: kIsWeb
                        ? null
                        : GestureDetector(
                            onTap: () async {
                              if (!await FlutterContacts.requestPermission(
                                  readonly: true)) {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content:
                                            Text('Contact permission denied')),
                                  );
                                }
                                return;
                              }

                              // Open contact picker and get selected contact with full details
                              final contact =
                                  await FlutterContacts.openExternalPick();

                              if (contact != null) {
                                // Update name field
                                if (contact.name.first.isNotEmpty ||
                                    contact.name.last.isNotEmpty) {
                                  final fullName = [
                                    contact.name.first,
                                    contact.name.last
                                  ].where((name) => name.isNotEmpty).join(' ');
                                  nameController.text = fullName;
                                }

                                // Update phone field
                                if (contact.phones.isNotEmpty) {
                                  String phoneNumber =
                                      contact.phones.first.number;
                                  // Remove any non-digit characters except + for international format
                                  phoneNumber = phoneNumber.replaceAll(
                                      RegExp(r'[^\d+]'), '');

                                  // Remove +91 prefix if it exists since the app already shows it statically
                                  if (phoneNumber.startsWith('+91')) {
                                    phoneNumber = phoneNumber.substring(
                                        3); // Remove first 3 characters (+91)
                                  }

                                  phoneController.text = phoneNumber;
                                }
                              }
                            },
                            child: const Icon(Icons.contact_page,
                                color: AppColors.thirdColor),
                          ),
                  ),
                ),
                verticalSpaceLessThanRegular,
                TextFormField(
                  controller: phoneController,
                  validator: Validators.validatePhoneNumber,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [
                    LengthLimitingTextInputFormatter(10),
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  decoration:  InputDecoration(
                    hintText: 'Phone number',
                    filled: true,
                    fillColor: Colors.white,
                    hintStyle: TextStyle(
                      color: AppColors.thirdColor,
                      fontSize: kIsWeb ? 16 : 16.sp,
                    ),
                    prefixIcon: Icon(Icons.phone, color: AppColors.thirdColor),
                  ),
                ),
                verticalSpaceTiny,
                Text(
                  'By sharing the number, you consent to WhatsApp updates.',
                  style: appTextTheme.bodySmall?.copyWith(
                    color: AppColors.secondary,
                    fontSize: kIsWeb ? 12 : 12.sp,
                  ),
                  textAlign: TextAlign.center,
                ),
                verticalSpaceRegular,
              ],
            ),
          ),
        ),
        verticalSpaceRegular,
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: StepperProgressWidget(
            totalSteps: totalSteps,
            currentStep: currentStep,
          ),
        ),
        verticalSpaceRegular,
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            onPressed: () async {
              if (formKey.currentState?.validate() ?? false) {
                AddressModel? address = await _selectAddress(context);
                if (address != null) {
                  final coordinates = (address.coordinates ?? '')
                      .replaceAll('(', '')
                      .replaceAll(')', '')
                      .split(',');
                  final newAddressPoint =
                      (addressPoint ?? AddressPoint()).copyWith(
                    addressId: address.id,
                    address: address.verbatimAddress,
                    contactName: nameController.text,
                    contactNumber: phoneController.text,
                    title: label,
                    lat: double.parse(coordinates.firstOrNull ?? '0'),
                    lng: double.parse(coordinates.lastOrNull ?? '0'),
                    addressName: address.addressName,
                  );
                  nameController.clear();
                  phoneController.clear();
                  onProceed(newAddressPoint);
                }
              }
            },
            child: const Text('Proceed'),
          ),
        ),
      ],
    );
  }

  Future<AddressModel?> _selectAddress(BuildContext context) async {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(MOBILE);

    final showAsBottomSheet = isMobile || isTablet;

    if (kIsWeb && !showAsBottomSheet) {
      return await showDialog(
          context: context,
          builder: (context) {
            final isTablet =
                ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
            return CommonWebModalSheet(
                child: SizedBox(
              width: isTablet
                  ? MediaQuery.of(context).size.width * 0.6
                  : MediaQuery.of(context).size.width * 0.35,
              height: MediaQuery.of(context).size.height * 0.5,
              child: SavedAddressModelSheet(
                selectedAddressId: addressPoint?.addressId,
                title: label,
              ),
            ));
          });
    }

    return await showModalBottomSheet<AddressModel?>(
      isDismissible: true,
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => SavedAddressModelSheet(
        selectedAddressId: addressPoint?.addressId,
        title: label,
      ),
    );
  }
}
