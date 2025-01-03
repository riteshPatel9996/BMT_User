import 'package:auto_route/annotations.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/symmetric_padding.dart';
import 'package:flutter/material.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/widgets/LabeledWidget.dart';
import '../widgets/business_details_section.dart';
import '../widgets/verify_modal_sheet.dart';
import '../widgets/wallet_card.dart';

@RoutePage()
class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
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
  void dispose() {
    _usernameController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _businessNameController.dispose();
    _businessPhoneController.dispose();
    _gstNumberController.dispose();
    _msmeNumberController.dispose();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: SymmetricPadding(
                  vertical: 24,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          InkWell(
                            onTap: () {
                              Navigator.pop(context);
                            },
                            child: const Icon(Icons.arrow_back_ios_new_rounded),
                          ),
                          Text(
                            "Your information",
                            style: appTextTheme.titleSmall,
                          )
                        ],
                      ),
                      verticalSpaceRegular,
                      Row(
                        children: [
                          Expanded(
                            child: WalletCard(
                                startColor: const Color(0xff61007D),
                                endColor: const Color(0xffB000E3),
                                title: "BookMyTask",
                                subtitle: "Savings ₹1,200",
                                action: "Explore benefits",
                                icon: Icons.chevron_right,
                                isTrue: true,
                                isPrice: false,
                                isTitle: false),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: WalletCard(
                                startColor: const Color(0xffFFBB00),
                                endColor: const Color(0xffFF9800),
                                title: "Your wallet balance",
                                subtitle: "₹0",
                                action: "Add money",
                                icon: Icons.chevron_right,
                                isTrue: false,
                                isPrice: false,
                                isTitle: false),
                          ),
                        ],
                      ),
                      verticalSpaceMedium,
                      Stack(
                        children: [
                          Container(
                            width: 100,
                            height: 100,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color(0xffF2F2F2),
                            ),
                            child: const Icon(
                              Icons.broken_image_outlined,
                              size: 40,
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
                      verticalSpaceMedium,
                      // Rest of the UI
                      LabeledWidget(
                        label: "Username",
                        child: TextField(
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
                      verticalSpaceRegular,
                      LabeledWidget(
                        label: "Your name",
                        child: TextField(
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
                      verticalSpaceRegular,
                      LabeledWidget(
                        label: "Phone number",
                        child: TextField(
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
                      verticalSpaceRegular,
                      LabeledWidget(
                        label: "Email address",
                        child: TextField(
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
                      verticalSpaceRegular,
                      BusinessDetailsSection(
                        businessNameController: _businessNameController,
                        businessPhoneController: _businessPhoneController,
                        gstNumberController: _gstNumberController,
                        msmeNumberController: _msmeNumberController,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(vertical: 24.0, horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 8.0,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ElevatedButton(
                    onPressed: () {
                      VerifyModalSheet.show(context);
                    },
                    child: Text(
                      "Update",
                      style: appTextTheme.bodyMedium,
                    )))
          ],
        ),
      ),
    );
  }
}
