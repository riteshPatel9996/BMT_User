import 'package:auto_route/annotations.dart';
import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/utility/app_utiles.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/symmetric_padding.dart';
import 'package:bookmytask/feature/user/provider/fetch_user_provider.dart';
import 'package:bookmytask/feature/user/repository/user_repository.dart';
import 'package:bookmytask/feature/profile/provider/enterprise_verification_provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../../../core/theme/text_theme.dart';
import '../../../../core/widgets/LabeledWidget.dart';
import '../../widgets/business_details_section.dart';
import '../../widgets/wallet_card_section_widget.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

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
      TextEditingController(text: '07ABCDE1234F1Z5');
  final TextEditingController _msmeNumberController =
      TextEditingController(text: 'UAN1234567890');

  File? _selectedImage;
  final GlobalKey _businessDetailsKey = GlobalKey();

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
  Widget _buildDefaultAvatar(String? userName) {
    String initial = 'U';
    if (userName != null && userName.isNotEmpty) {
      initial = userName[0].toUpperCase();
    }

    return Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [
            AppColors.secondary.withOpacity(0.7),
            AppColors.secondary,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Text(
          initial,
          style: TextStyle(
            fontSize: kIsWeb ? 40 : 40.sp,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Future<void> _refreshData() async {
    // Refresh both user data and enterprise verification status
    ref.invalidate(fetchCurrentUserProvider);
    await ref
        .read(enterpriseVerificationProvider.notifier)
        .fetchEnterpriseStatus();
  }

  @override
  void initState() {
    super.initState();
    // Fetch enterprise verification status when page loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(enterpriseVerificationProvider.notifier).fetchEnterpriseStatus();
    });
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
                child: RefreshIndicator(
                  onRefresh: _refreshData,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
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
                                child: const Icon(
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
                          const WalletCardSectionWidget(
                            showRow: false,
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
                                child: ClipOval(
                                  child: _selectedImage != null
                                      ? Image.file(
                                    _selectedImage!,
                                    width: 100,
                                    height: 100,
                                    fit: BoxFit.cover,
                                  )
                                      : user.profileImage != null && user.profileImage!.isNotEmpty
                                      ? CachedNetworkImage(
                                    imageUrl: user.profileImage!,
                                    width: 100,
                                    height: 100,
                                    fit: BoxFit.cover,
                                    placeholder: (context, url) => const Center(
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    ),
                                    errorWidget: (context, url, error) => Container(
                                      width: 100,
                                      height: 100,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: LinearGradient(
                                          colors: [
                                            AppColors.secondary.withOpacity(0.7),
                                            AppColors.secondary,
                                          ],
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                        ),
                                      ),
                                      child: Center(
                                        child: Text(
                                          user.name != null && user.name!.isNotEmpty
                                              ? user.name![0].toUpperCase()
                                              : 'U',
                                          style: TextStyle(
                                            fontSize: kIsWeb ? 40 : 40.sp,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                  )
                                      : Container(
                                    width: 100,
                                    height: 100,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: LinearGradient(
                                        colors: [
                                          AppColors.secondary.withOpacity(0.7),
                                          AppColors.secondary,
                                        ],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                    ),
                                    child: Center(
                                      child: Text(
                                        user.name != null && user.name!.isNotEmpty
                                            ? user.name![0].toUpperCase()
                                            : 'U',
                                        style: TextStyle(
                                          fontSize: kIsWeb ? 40 : 40.sp,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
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
                          ),                          // Stack(
                          //   children: [
                          //     Container(
                          //       width: 100,
                          //       height: 100,
                          //       decoration: BoxDecoration(
                          //         shape: BoxShape.circle,
                          //         color: const Color(0xffF2F2F2),
                          //         image: _selectedImage != null
                          //             ? DecorationImage(
                          //                 image: FileImage(_selectedImage!),
                          //                 fit: BoxFit.cover,
                          //               )
                          //             : user.profileImage != null
                          //             ? DecorationImage(
                          //           image: NetworkImage(user.profileImage!),
                          //           fit: BoxFit.cover,
                          //         )
                          //             :  const DecorationImage(
                          //           image: AssetImage(AppPaths.userImg),
                          //           fit: BoxFit.cover,
                          //         ),
                          //       ),
                          //       // child: _selectedImage == null &&
                          //       //         user.profileImage == null
                          //       //     ? const Icon(
                          //       //         Icons.broken_image_outlined,
                          //       //         size: 40,
                          //       //         color: Color(0xffCACACA),
                          //       //       )
                          //       //     : null,
                          //     ),
                          //     Positioned(
                          //       bottom: 2,
                          //       right: 0,
                          //       child: InkWell(
                          //         onTap: _pickImage,
                          //         child: Container(
                          //           padding: const EdgeInsets.all(4),
                          //           decoration: const BoxDecoration(
                          //             color: Color(0xffCACACA),
                          //             shape: BoxShape.circle,
                          //           ),
                          //           child: const Icon(
                          //             Icons.edit_outlined,
                          //             color: Colors.white,
                          //             size: 20,
                          //           ),
                          //         ),
                          //       ),
                          //     ),
                          //   ],
                          // ),
                          verticalSpaceMedium,
                          LabeledWidget(
                            label: "Username",
                            child: TextField(
                              controller: _usernameController
                                ..text = user.userName ?? '',
                              decoration: const InputDecoration(
                                border: OutlineInputBorder(
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(8)),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(8)),
                                  borderSide:
                                      BorderSide(color: Color(0xffCACACA)),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(8)),
                                  borderSide:
                                      BorderSide(color: Color(0xffCACACA)),
                                ),
                              ),
                            ),
                          ),
                          verticalSpaceRegular,
                          LabeledWidget(
                            label: "Your name",
                            child: TextField(
                              controller: _nameController
                                ..text = user.name ?? '',
                              decoration: const InputDecoration(
                                border: OutlineInputBorder(
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(8)),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(8)),
                                  borderSide:
                                      BorderSide(color: Color(0xffCACACA)),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(8)),
                                  borderSide:
                                      BorderSide(color: Color(0xffCACACA)),
                                ),
                                contentPadding: EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 12),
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
                              readOnly: true,
                              decoration: const InputDecoration(
                                border: OutlineInputBorder(
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(8)),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(8)),
                                  borderSide:
                                      BorderSide(color: Color(0xffCACACA)),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(8)),
                                  borderSide:
                                      BorderSide(color: Color(0xffCACACA)),
                                ),
                              ),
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
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(8)),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(8)),
                                  borderSide:
                                      BorderSide(color: Color(0xffCACACA)),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(8)),
                                  borderSide:
                                      BorderSide(color: Color(0xffCACACA)),
                                ),
                              ),
                            ),
                          ),
                          verticalSpaceRegular,
                          // BusinessDetailsSection(
                          //   key: _businessDetailsKey,
                          //   businessNameController: _businessNameController,
                          //   businessPhoneController: _businessPhoneController,
                          //   gstNumberController: _gstNumberController,
                          //   msmeNumberController: _msmeNumberController,
                          //   onAddressChanged: (billingAddress, shippingAddress) {
                          //     // Handle address changes if needed
                          //     print("Billing Address: ${billingAddress.toMap()}");
                          //     if (shippingAddress != null) {
                          //       print("Shipping Address: ${shippingAddress.toMap()}");
                          //     }
                          //   },
                          // ),
                        ],
                      ),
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

    // Check if there are any changes
    final hasImageChange = _selectedImage != null;
    final hasUserNameChange =
        _usernameController.text != (userDetails.userName ?? '');
    final hasNameChange = _nameController.text != (userDetails.name ?? '');
    final hasPhoneChange =
        _phoneController.text != (userDetails.phoneNumber ?? '');
    final hasEmailChange = _emailController.text != (userDetails.email ?? '');

    final hasUserChanges = hasImageChange ||
        hasUserNameChange ||
        hasNameChange ||
        hasPhoneChange ||
        hasEmailChange;

    // Check if business details are expanded and have changes
    final businessDetailsState = _businessDetailsKey.currentState as dynamic;
    final hasBusinessChanges = businessDetailsState != null &&
        businessDetailsState.isBusinessDetailsExpanded &&
        (_businessNameController.text != '8Masons' ||
            _businessPhoneController.text != '+91 9333938493' ||
            _gstNumberController.text != '07ABCDE1234F1Z5' ||
            _msmeNumberController.text != 'UAN1234567890');

    // If no changes at all, show message and return
    if (!hasUserChanges && !hasBusinessChanges) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No changes to update')),
        );
      }
      return;
    }

    // Step 1: Handle profile image upload if needed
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

    // Step 2: Update user information only if there are user changes
    if (hasUserChanges) {
      final updatedUser = userDetails.copyWith(
        userName: _usernameController.text.isNotEmpty
            ? _usernameController.text
            : null,
        name: _nameController.text.isNotEmpty ? _nameController.text : null,
        phoneNumber:
            _phoneController.text.isNotEmpty ? _phoneController.text : null,
        email: _emailController.text.isNotEmpty ? _emailController.text : null,
        profileImage: newImageUrl ?? userDetails.profileImage,
      );

      final userUpdateResult =
          await ref.read(userRepositoryProvider).editUser(updatedUser);

      // Step 3: Handle user update result
      userUpdateResult.fold(
        (failure) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                  content: Text(failure.message ?? 'Failed to update profile')),
            );
          }
          return;
        },
        (r) {
          // User update successful, now handle enterprise verification if needed
          _handleEnterpriseVerification(hasUserChanges, hasBusinessChanges);
        },
      );
    } else {
      // No user changes, just handle enterprise verification
      _handleEnterpriseVerification(hasUserChanges, hasBusinessChanges);
    }
  }

  Future<void> _handleEnterpriseVerification(
      bool hasUserChanges, bool hasBusinessChanges) async {
    // Check if business details section is expanded and has data
    final businessDetailsState = _businessDetailsKey.currentState as dynamic;
    if (businessDetailsState != null &&
        businessDetailsState.isBusinessDetailsExpanded &&
        hasBusinessChanges) {
      // Submit enterprise verification
      final verificationSubmitted =
          await businessDetailsState.submitEnterpriseVerification();

      if (verificationSubmitted) {
        // Wait for the provider to update with the correct message
        await Future.delayed(const Duration(milliseconds: 100));
        final verificationState = ref.read(enterpriseVerificationProvider);

        if (mounted) {
          if (hasUserChanges) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                  content: Text(
                      'Profile updated and verification submitted successfully')),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                  content: Text(verificationState.message ??
                      'Verification submitted successfully')),
            );
          }
          Navigator.pop(context);
        }
      } else {
        // Show profile update success only
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Profile updated successfully')),
          );
          Navigator.pop(context);
        }
      }
    } else {
      // Show profile update success only
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated successfully')),
        );
        Navigator.pop(context);
      }
    }

    setState(() {
      _selectedImage = null;
    });
    ref.invalidate(fetchCurrentUserProvider);
  }
}
