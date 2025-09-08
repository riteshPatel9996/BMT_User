import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/feature/auth/screens/otp_verification_page.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/widgets/wallet_widget.dart';
import 'package:flutter/material.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utility/design_utility.dart';
import '../../../../core/widgets/LabeledWidget.dart';
import '../../widgets/business_details_section.dart';

class YourInformation extends StatefulWidget {
  YourInformation({super.key});

  @override
  State<YourInformation> createState() => _YourInformationState();
}

class _YourInformationState extends State<YourInformation> {
  final TextEditingController _usernameController =
      TextEditingController(text: '@Jdoe');
  final TextEditingController _nameController =
      TextEditingController(text: 'John Doe');
  final TextEditingController _phoneController =
      TextEditingController(text: '+91 8977 292839');
  final TextEditingController _emailController =
      TextEditingController(text: 'john@gmail.com');
  final TextEditingController _businessNameController =
      TextEditingController(text: '8Masons');
  final TextEditingController _businessPhoneController =
      TextEditingController(text: '+91 9333938493');
  final TextEditingController _gstNumberController =
      TextEditingController(text: '382939923 239203 23023');
  final TextEditingController _msmeNumberController =
      TextEditingController(text: '239203 23023');

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        isMobile || isTablet ? verticalSpaceRegular : const SizedBox.shrink(),
        const WalletScreenWidgets(),
        verticalSpaceSemiLarge,
        isMobile
            ? Stack(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xffF2F2F2),
                    ),
                    child: const Icon(
                      Icons.broken_image_outlined,
                      size: 32,
                      color: Color(0xffCACACA),
                    ),
                  ),
                  Positioned(
                    bottom: 2,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Color(0xffCACACA),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.edit_outlined,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              )
            : const SizedBox.shrink(),
        isMobile ? verticalSpaceRegular : const SizedBox.shrink(),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            isMobile
                ? const SizedBox.shrink()
                : Stack(
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xffF2F2F2),
                        ),
                        child: const Icon(
                          Icons.broken_image_outlined,
                          size: 32,
                          color: Color(0xffCACACA),
                        ),
                      ),
                      Positioned(
                        bottom: 2,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Color(0xffCACACA),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.edit_outlined,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
            horizontalSpaceRegular,
            Expanded(
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: LabeledWidget(
                          label: "Username",
                          child: TextField(
                            style: appTextTheme.labelMedium?.copyWith(
                                color: AppColors.secondary,
                                fontSize: isMobile ? 16 : 18),
                            controller: _usernameController,
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.all(Radius.circular(8)),
                              ),
                              contentPadding: EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 12),
                            ),
                          ),
                        ),
                      ),
                      horizontalSpaceRegular,
                      Expanded(
                        child: LabeledWidget(
                          label: "Your name",
                          child: TextField(
                            style: appTextTheme.labelMedium?.copyWith(
                                color: AppColors.secondary,
                                fontSize: isMobile ? 16 : 18),
                            controller: _nameController,
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.all(Radius.circular(8)),
                              ),
                              contentPadding: EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  verticalSpaceMedium,
                  Row(
                    children: [
                      Expanded(
                        child: LabeledWidget(
                          label: "Phone number",
                          child: TextField(
                            style: appTextTheme.labelMedium?.copyWith(
                                color: AppColors.secondary,
                                fontSize: isMobile ? 16 : 18),
                            controller: _phoneController,
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.all(Radius.circular(8)),
                              ),
                              contentPadding: EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 12),
                            ),
                          ),
                        ),
                      ),
                      horizontalSpaceRegular,
                      Expanded(
                        child: LabeledWidget(
                          label: "Email address",
                          child: TextField(
                            style: appTextTheme.labelMedium?.copyWith(
                                color: AppColors.secondary,
                                fontSize: isMobile ? 16 : 18),
                            controller: _emailController,
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.all(Radius.circular(8)),
                              ),
                              contentPadding: EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  verticalSpaceMedium,
                  BusinessDetailsSection(
                    businessNameController: _businessNameController,
                    businessPhoneController: _businessPhoneController,
                    gstNumberController: _gstNumberController,
                    msmeNumberController: _msmeNumberController,
                    onAddressChanged: (billingAddress, shippingAddress) {
                      print("Billing Address: ${billingAddress.toMap()}");
                      if (shippingAddress != null) {
                        print("Shipping Address: ${shippingAddress.toMap()}");
                      }
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
        verticalSpaceRegular,
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                side: const BorderSide(color: AppColors.primary),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () {},
              child: Text(
                'Cancel',
                style: appTextTheme.labelMedium?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
            horizontalSpaceRegular,
            ElevatedButton(
              onPressed: () {
                showDialog(
                  context: context,
                  barrierDismissible: true,
                  builder: (BuildContext context) {
                    return const WebVerifyDialog();
                  },
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xff61007D),
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              ),
              child: Text(
                'Update',
                style: appTextTheme.labelMedium?.copyWith(color: Colors.white),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class WebVerifyDialog extends StatelessWidget {
  const WebVerifyDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.0),
      ),
      contentPadding: const EdgeInsets.all(24),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Title
          Text("Verify", style: appTextTheme.titleLarge),
          const SizedBox(height: 16),

          // Subtitle
          Text("We have sent you a 4 digit code on +91 9283929484",
              textAlign: TextAlign.center,
              style: appTextTheme.displaySmall
                  ?.copyWith(fontSize: 14, color: Color(0xff6A6A6A))),
          const SizedBox(height: 16),

          const SizedBox(width: 480, child: OtpInput()),
          verticalSpaceSmall,
          const Divider(
            color: Color(0xffCACACA),
          ),
          verticalSpaceSmall,
          // Countdown Timer
          Text("00:32",
              style:
                  appTextTheme.titleSmall?.copyWith(color: Color(0xffCACACA))),
          const SizedBox(height: 24),
          // Confirm Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context); // Close the dialog
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xff61007D),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
              ),
              child: Text("Confirm",
                  style: appTextTheme.displaySmall
                      ?.copyWith(fontSize: 24, color: Color(0xffCACACA))),
            ),
          ),
        ],
      ),
    );
  }
}
