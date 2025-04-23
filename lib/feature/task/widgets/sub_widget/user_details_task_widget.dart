import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/common_textfield_widget.dart';
import 'package:bookmytask/feature/task/providers/booking_notifier.dart';
import 'package:bookmytask/feature/user/provider/fetch_user_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class UserDetailsModelSheet extends ConsumerStatefulWidget {
  const UserDetailsModelSheet({super.key});

  @override
  ConsumerState<UserDetailsModelSheet> createState() =>
      _UserDetailsModelSheetState();
}

class _UserDetailsModelSheetState extends ConsumerState<UserDetailsModelSheet> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final bookingData = ref.read(bookingProvider);
      final userDetails = ref.read(fetchCurrentUserProvider).value;
      if (bookingData.name?.isNotEmpty == true) {
        nameController.text = bookingData.name ?? '';
      } else if (userDetails != null) {
        nameController.text = userDetails.name ?? '';
      }
      if (bookingData.phoneNumber?.isNotEmpty == true) {
        phoneController.text = bookingData.phoneNumber ?? '';
      } else if (userDetails != null) {
        phoneController.text = userDetails.phoneNumber ?? '';
      }
    });
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: DraggableScrollableSheet(
        initialChildSize: 0.4,
        minChildSize: 0.4,
        maxChildSize: 0.8,
        builder: (context, scrollController) {
          return Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: Colors.white,
            ),
            child: SingleChildScrollView(
              controller: scrollController,
              child: Padding(
                padding:
                    EdgeInsets.fromLTRB(16.0, 16.0, 16.0, bottomInset + 16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Your details',
                        style: appTextTheme.titleMedium
                            ?.copyWith(color: AppColors.primary)),
                    verticalSpaceRegular,
                    Text(
                        'Booking details will be shared via WhatsApp at the number you provide. The taskman may also contact you for directions if needed.',
                        style: appTextTheme.displaySmall
                            ?.copyWith(color: AppColors.secondary)),
                    verticalSpaceMedium,
                    CustomTextFieldWidget(
                      controller: nameController,
                      hintText: "Name",
                      prefixIcon: Icons.person_outline,
                    ),
                    verticalSpaceSmall,
                    CustomTextFieldWidget(
                      controller: phoneController,
                      hintText: "Phone number",
                      prefixIcon: Icons.phone_outlined,
                      isPhone: true,
                    ),
                    verticalSpaceMedium,
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          final name = nameController.text.trim();
                          final phone = phoneController.text.trim();
                          ref
                              .read(bookingProvider.notifier)
                              .updateName(name, phone);
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text('Submit',
                            style: appTextTheme.bodyMedium
                                ?.copyWith(color: Colors.white)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}




