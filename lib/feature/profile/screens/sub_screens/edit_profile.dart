import 'package:auto_route/annotations.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/utility/app_utiles.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/symmetric_padding.dart';
import 'package:bookmytask/feature/user/provider/fetch_user_provider.dart';
import 'package:bookmytask/feature/user/repository/user_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../../../core/theme/text_theme.dart';
import '../../../../core/widgets/LabeledWidget.dart';
import '../../widgets/business_details_section.dart';
import '../../widgets/wallet_card.dart';

@RoutePage()
class EditProfilePage extends ConsumerStatefulWidget {
  const EditProfilePage({super.key});

  @override
  ConsumerState<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends ConsumerState<EditProfilePage> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _businessNameController =
      TextEditingController(text: '8Masons');
  final TextEditingController _businessPhoneController =
      TextEditingController(text: '+91 9333938493');
  final TextEditingController _gstNumberController =
      TextEditingController(text: '382939923 239203 23023');
  final TextEditingController _msmeNumberController =
      TextEditingController(text: '239203 23023');

  String? _tempImagePath;
  File? _selectedImage;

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
    final userDetails = ref.watch(fetchCurrentUserProvider);
    return Scaffold(
      body: SafeArea(
        child: userDetails.when(
          data: (user) => Column(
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
                            GestureDetector(
                              onTap: () {
                                Navigator.pop(context);
                              },
                              child:  const Icon(
                                Icons.arrow_back_ios,
                                size: 16,
                                color: AppColors.secondary,
                              ),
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
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: const Color(0xffF2F2F2),
                                image: _selectedImage != null
                                    ? DecorationImage(
                                        image: FileImage(_selectedImage!),
                                        fit: BoxFit.cover,
                                      )
                                    : user.profileImage != null
                                        ? DecorationImage(
                                            image: NetworkImage(
                                                user.profileImage!),
                                            fit: BoxFit.cover,
                                          )
                                        : null,
                              ),
                              child: _selectedImage == null &&
                                      user.profileImage == null
                                  ? const Icon(
                                      Icons.broken_image_outlined,
                                      size: 40,
                                      color: Color(0xffCACACA),
                                    )
                                  : null,
                            ),
                            Positioned(
                              bottom: 2,
                              right: 0,
                              child: InkWell(
                                onTap: _pickImage,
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
                            ),
                          ],
                        ),
                        verticalSpaceMedium,
                        LabeledWidget(
                          label: "Username",
                          child: TextField(
                            controller: _usernameController
                              ..text = user.userName ?? '',
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.all(Radius.circular(8)),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.all(Radius.circular(8)),
                                borderSide: BorderSide(color: Color(0xffCACACA)),

                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.all(Radius.circular(8)),
                                borderSide: BorderSide(color: Color(0xffCACACA)),
                              ),),
                          ),
                        ),
                        verticalSpaceRegular,
                        LabeledWidget(
                          label: "Your name",
                          child:

                          TextField(
                            controller: _nameController..text = user.name ?? '',
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.all(Radius.circular(8)),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.all(Radius.circular(8)),
                                borderSide: BorderSide(color: Color(0xffCACACA)),

                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.all(Radius.circular(8)),
                                borderSide: BorderSide(color: Color(0xffCACACA)),
                              ),
                              contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            ),
                            // decoration: const InputDecoration(
                            //   border: OutlineInputBorder(
                            //     borderRadius:
                            //         BorderRadius.all(Radius.circular(8)),
                            //   ),
                            //   contentPadding: EdgeInsets.symmetric(
                            //       horizontal: 16, vertical: 12),
                            // ),
                          ),
                        ),
                        verticalSpaceRegular,
                        LabeledWidget(
                          label: "Phone number",
                          child: TextField(
                            controller: _phoneController
                              ..text = user.phoneNumber ?? '',
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.all(Radius.circular(8)),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.all(Radius.circular(8)),
                                borderSide: BorderSide(color: Color(0xffCACACA)),

                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.all(Radius.circular(8)),
                                borderSide: BorderSide(color: Color(0xffCACACA)),
                              ),),
                          ),
                        ),
                        verticalSpaceRegular,
                        LabeledWidget(
                          label: "Email address",
                          child: TextField(
                            controller: _emailController
                              ..text = user.email ?? '',
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.all(Radius.circular(8)),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.all(Radius.circular(8)),
                                borderSide: BorderSide(color: Color(0xffCACACA)),

                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.all(Radius.circular(8)),
                                borderSide: BorderSide(color: Color(0xffCACACA)),
                              ),),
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
              AppUtils.ContainerActionButton(
                  context: context,
                  text: "Update",
                  onPressed: () {
                    //VerifyModalSheet.show(context);
                    _updateUserDetails();
                  }),
            ],
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => Center(
            child: Text('Error: $error'),
          ),
        ),
      ),
    );
  }

  Future<void> _pickImage() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 80,
      );

      if (image == null) return;

      setState(() {
        _selectedImage = File(image.path);
        _tempImagePath = image.path;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error picking image: ${e.toString()}')),
        );
      }
    }
  }

  Future<void> _updateUserDetails() async {
    final userDetails = ref.read(fetchCurrentUserProvider).value;
    if (userDetails == null) return;

    String? newImageUrl;
    if (_selectedImage != null) {
      final result = await ref
          .read(userRepositoryProvider)
          .uploadProfileImage(_selectedImage!);
      final either = result.fold(
        (failure) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                  content: Text(failure.message ?? 'Failed to upload image')),
            );
          }
          return null;
        },
        (url) => url,
      );
      if (either == null) return;
      newImageUrl = either;
    }

    final updatedUser = userDetails.copyWith(
      userName:
          _usernameController.text.isNotEmpty ? _usernameController.text : null,
      name: _nameController.text.isNotEmpty ? _nameController.text : null,
      phoneNumber:
          _phoneController.text.isNotEmpty ? _phoneController.text : null,
      email: _emailController.text.isNotEmpty ? _emailController.text : null,
      profileImage: newImageUrl ?? userDetails.profileImage,
    );

    final result = await ref.read(userRepositoryProvider).editUser(updatedUser);
    result.fold(
      (failure) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(failure.message ?? 'An error occurred')),
          );
        }
      },
      (r) {
        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Profile updated successfully')),
          );
        }
        setState(() {
          _selectedImage = null;
          _tempImagePath = null;
        });
        ref.invalidate(fetchCurrentUserProvider);
      },
    );
  }
}
