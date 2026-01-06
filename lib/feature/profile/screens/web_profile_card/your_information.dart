import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/feature/auth/screens/otp_verification_page.dart';
import 'package:bookmytask/feature/auth/widgets/otp_input_field.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/widgets/wallet_widget.dart';
import 'package:bookmytask/feature/user/provider/fetch_user_provider.dart';
import 'package:bookmytask/feature/user/repository/user_repository.dart';
import 'package:bookmytask/feature/profile/provider/enterprise_verification_provider.dart';
import 'package:bookmytask/core/provider/supabase_storage_provider.dart';
import 'package:uuid/uuid.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utility/design_utility.dart';
import '../../../../core/utility/app_utiles.dart';
import '../../../../core/widgets/LabeledWidget.dart';
import 'package:flutter/services.dart';
import '../../widgets/business_details_section.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class YourInformation extends ConsumerStatefulWidget {
  final VoidCallback? onWalletTap;
  final VoidCallback? onReferEarnTap;
  
  YourInformation({super.key, this.onWalletTap, this.onReferEarnTap});

  @override
  ConsumerState<YourInformation> createState() => _YourInformationState();
}

class _YourInformationState extends ConsumerState<YourInformation> {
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
  final GlobalKey _businessDetailsKey = GlobalKey();
  File? _selectedImage;
  Uint8List? _selectedImageBytes; // For web platform
  XFile? _selectedXFile; // Store XFile for web upload

  @override
  void initState() {
    super.initState();
    // Initialize controllers when user data is available
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeControllers();
      // Also fetch enterprise verification status
      ref.read(enterpriseVerificationProvider.notifier).fetchEnterpriseStatus();
    });
  }

  void _initializeControllers() {
    final userDetails = ref.read(fetchCurrentUserProvider).value;
    if (userDetails != null) {
      _usernameController.text = userDetails.userName ?? '';
      _nameController.text = userDetails.name ?? '';
      final phoneNumber = userDetails.phoneNumber ?? '';
      if (phoneNumber.isNotEmpty) {
        // Use AppUtils.formatPhoneNumber which handles +91 prefix properly
        final formatted = AppUtils.formatPhoneNumber(phoneNumber);
        _phoneController.text = formatted;
      } else {
        _phoneController.text = '';
      }
      _emailController.text = userDetails.email ?? '';
    }
  }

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
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
    final userDetails = ref.watch(fetchCurrentUserProvider);

    // Update controllers when user data changes
    userDetails.whenData((user) {
      _usernameController.text = user.userName ?? '';
      _nameController.text = user.name ?? '';
      // Format phone number using AppUtils to ensure proper display
      final phoneNumber = user.phoneNumber ?? '';
      if (phoneNumber.isNotEmpty) {
        // Use AppUtils.formatPhoneNumber which handles +91 prefix properly
        final formatted = AppUtils.formatPhoneNumber(phoneNumber);
        _phoneController.text = formatted;
      } else {
        _phoneController.text = '';
      }
      _emailController.text = user.email ?? '';
    });

    return userDetails.when(
      data: (user) => _buildProfileForm(context, isTablet, isMobile, user),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(
        child: Text('Error: $error'),
      ),
    );
  }

  Widget _buildProfileForm(BuildContext context, bool isTablet, bool isMobile, user) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        isMobile || isTablet ? verticalSpaceRegular : const SizedBox.shrink(),
        WalletScreenWidgets(
          onWalletTap: widget.onWalletTap,
          onReferEarnTap: widget.onReferEarnTap,
        ),
        verticalSpaceSemiLarge,
        isMobile
            ? Stack(
                children: [
                  GestureDetector(
                    onTap: _pickImage,
                    child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xffF2F2F2),
                      ),
                      child: ClipOval(
                        child: _selectedImageBytes != null
                            ? Image.memory(
                                _selectedImageBytes!,
                                width: 80,
                                height: 80,
                                fit: BoxFit.cover,
                              )
                            : _selectedImage != null && !kIsWeb
                                ? Image.file(
                                    _selectedImage!,
                                    width: 80,
                                    height: 80,
                              fit: BoxFit.cover,
                            )
                                : user.profileImage != null && user.profileImage!.isNotEmpty
                                    ? CachedNetworkImage(
                                        imageUrl: user.profileImage!,
                                        width: 80,
                                        height: 80,
                                        fit: BoxFit.cover,
                                        placeholder: (context, url) => const Center(
                                          child: CircularProgressIndicator(),
                                        ),
                                        errorWidget: (context, url, error) => const Icon(
                            Icons.broken_image_outlined,
                            size: 32,
                            color: Color(0xffCACACA),
                                        ),
                                      )
                                    : const Icon(
                                        Icons.broken_image_outlined,
                                        size: 32,
                                        color: Color(0xffCACACA),
                                      ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 2,
                    right: 0,
                    child: GestureDetector(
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
                      GestureDetector(
                        onTap: _pickImage,
                        child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xffF2F2F2),
                          ),
                          child: ClipOval(
                            child: _selectedImageBytes != null
                                ? Image.memory(
                                    _selectedImageBytes!,
                                    width: 80,
                                    height: 80,
                                    fit: BoxFit.cover,
                                  )
                                : _selectedImage != null && !kIsWeb
                                    ? Image.file(
                                        _selectedImage!,
                                        width: 80,
                                        height: 80,
                                  fit: BoxFit.cover,
                                )
                                    : user.profileImage != null && user.profileImage!.isNotEmpty
                                        ? CachedNetworkImage(
                                            imageUrl: user.profileImage!,
                                            width: 80,
                                            height: 80,
                                            fit: BoxFit.cover,
                                            placeholder: (context, url) => const Center(
                                              child: CircularProgressIndicator(),
                                            ),
                                            errorWidget: (context, url, error) => const Icon(
                                Icons.broken_image_outlined,
                                size: 32,
                                color: Color(0xffCACACA),
                                            ),
                                          )
                                        : const Icon(
                                            Icons.broken_image_outlined,
                                            size: 32,
                                            color: Color(0xffCACACA),
                                          ),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 2,
                        right: 0,
                        child: GestureDetector(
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
            isMobile ?horizontalSpaceRegular : horizontalSpaceSemiLarge ,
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
                            keyboardType: TextInputType.phone,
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
                  //Comment the enterprise work for now
                  // BusinessDetailsSection(
                  //   key: _businessDetailsKey,
                  //   businessNameController: _businessNameController,
                  //   businessPhoneController: _businessPhoneController,
                  //   gstNumberController: _gstNumberController,
                  //   msmeNumberController: _msmeNumberController,
                  //   onAddressChanged: (billingAddress, shippingAddress) {
                  //     print("Billing Address: ${billingAddress.toMap()}");
                  //     if (shippingAddress != null) {
                  //       print("Shipping Address: ${shippingAddress.toMap()}");
                  //     }
                  //   },
                  // ),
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
                _updateUserDetails();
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

      if (kIsWeb) {
        // For web, read bytes for display and store XFile for upload
        final bytes = await image.readAsBytes();
        if (mounted) {
          setState(() {
            _selectedImageBytes = bytes;
            _selectedXFile = image;
            _selectedImage = null; // Clear File reference for web
          });
        }
      } else {
        // For mobile, use File
        setState(() {
          _selectedImage = File(image.path);
          _selectedImageBytes = null; // Clear bytes for mobile
          _selectedXFile = null; // Clear XFile for mobile
        });
      }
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
    final hasImageChange = _selectedImage != null || _selectedImageBytes != null || _selectedXFile != null;
    final hasUserNameChange = _usernameController.text != (userDetails.userName ?? '');
    final hasNameChange = _nameController.text != (userDetails.name ?? '');
    // Compare phone numbers properly - normalize both before comparison
    final currentPhone = userDetails.phoneNumber ?? '';
    // Normalize current phone: remove +91 prefix and extract digits
    String normalizedCurrentPhone = currentPhone.startsWith('+91')
        ? currentPhone.substring(3).trim().replaceAll(RegExp(r'[^\d]'), '')
        : currentPhone.replaceAll(RegExp(r'[^\d]'), '');
    
    // Normalize new phone from controller: remove +91 prefix and extract digits
    String normalizedNewPhone = _phoneController.text.trim();
    if (normalizedNewPhone.startsWith('+91')) {
      normalizedNewPhone = normalizedNewPhone.substring(3).trim();
    }
    normalizedNewPhone = normalizedNewPhone.replaceAll(RegExp(r'[^\d]'), '');
    
    final hasPhoneChange = normalizedNewPhone != normalizedCurrentPhone;
    final hasEmailChange = _emailController.text != (userDetails.email ?? '');
    
    final hasUserChanges = hasImageChange || hasUserNameChange || hasNameChange || hasPhoneChange || hasEmailChange;
    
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
    if (_selectedImage != null || _selectedXFile != null) {
      if (kIsWeb && _selectedImageBytes != null && _selectedXFile != null) {
        // For web, use uploadBinary with bytes
        try {
          final imagePath = 'user_profile_image/${const Uuid().v4().toString()}';
          final supabaseStorage = ref.read(supabaseStorageProvider);
          
          await supabaseStorage
              .from('user-profile-image')
              .uploadBinary(imagePath, _selectedImageBytes!);
          
          final downloadUrl = supabaseStorage
              .from('user-profile-image')
              .getPublicUrl(imagePath);
          
          newImageUrl = downloadUrl;
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                  content: Text('Failed to upload image: ${e.toString()}')),
            );
          }
          return;
        }
      } else if (_selectedImage != null) {
        // For mobile, use File upload through repository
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
        if (either == null) return; // Don't proceed if image upload failed
        newImageUrl = either;
      }
    }

    // Step 2: Update user information only if there are user changes
    if (hasUserChanges) {
      // Format phone number properly - ensure it has +91 prefix without duplicates
      String? formattedPhoneNumber;
      if (_phoneController.text.isNotEmpty) {
        final phoneText = _phoneController.text.trim();
        // Remove any existing +91 prefix and spaces to avoid duplicates
        String cleanedPhone = phoneText;
        if (phoneText.startsWith('+91')) {
          cleanedPhone = phoneText.substring(3).trim();
        }
        // Extract only digits
        cleanedPhone = cleanedPhone.replaceAll(RegExp(r'[^\d]'), '');
        // Add +91 prefix if we have digits
        if (cleanedPhone.isNotEmpty) {
          formattedPhoneNumber = '+91$cleanedPhone';
        }
      }
      
      final updatedUser = userDetails.copyWith(
        userName: _usernameController.text.isNotEmpty ? _usernameController.text : null,
        name: _nameController.text.isNotEmpty ? _nameController.text : null,
        phoneNumber: formattedPhoneNumber,
        email: _emailController.text.isNotEmpty ? _emailController.text : null,
        profileImage: newImageUrl ?? userDetails.profileImage,
      );

      final userUpdateResult = await ref.read(userRepositoryProvider).editUser(updatedUser);
      
      // Step 2: Handle user update result
      userUpdateResult.fold(
        (failure) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(failure.message ?? 'Failed to update profile')),
            );
          }
          return;
        },
        (r) {
          // Clear selected image after successful update
          setState(() {
            _selectedImage = null;
            _selectedImageBytes = null;
            _selectedXFile = null;
          });
          // User update successful, now handle enterprise verification if needed
          _handleEnterpriseVerification(hasUserChanges, hasBusinessChanges);
        },
      );
    } else {
      // No user changes, just handle enterprise verification
      _handleEnterpriseVerification(hasUserChanges, hasBusinessChanges);
    }
  }

  Future<void> _handleEnterpriseVerification(bool hasUserChanges, bool hasBusinessChanges) async {
    // Check if business details section is expanded and has data
    final businessDetailsState = _businessDetailsKey.currentState as dynamic;
    if (businessDetailsState != null && businessDetailsState.isBusinessDetailsExpanded && hasBusinessChanges) {
      // Submit enterprise verification
      final verificationSubmitted = await businessDetailsState.submitEnterpriseVerification();
      
      if (verificationSubmitted) {
        // Wait for the provider to update with the correct message
        await Future.delayed(const Duration(milliseconds: 100));
        final verificationState = ref.read(enterpriseVerificationProvider);
        
        if (mounted) {
          if (hasUserChanges) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Profile updated and verification submitted successfully')),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(verificationState.message ?? 'Verification submitted successfully')),
            );
          }
        }
      } else {
        // Show profile update success only
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Profile updated successfully')),
          );
        }
      }
    } else {
      // Show profile update success only
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated successfully')),
        );
      }
    }

    ref.invalidate(fetchCurrentUserProvider);
  }
}

class WebVerifyDialog extends StatelessWidget {
  WebVerifyDialog({super.key});
  final TextEditingController controller = TextEditingController();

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
                  ?.copyWith(fontSize: kIsWeb ? 14 : 14.sp, color: Color(0xff6A6A6A))),
          const SizedBox(height: 16),

           SizedBox(width: 480, child: OtpInputField(controller: controller)),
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
                      ?.copyWith(fontSize: kIsWeb ? 24 : 24.sp, color: Color(0xffCACACA))),
            ),
          ),
        ],
      ),
    );
  }
}
