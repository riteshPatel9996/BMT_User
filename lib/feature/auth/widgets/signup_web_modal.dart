import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/provider/is_loading_provider.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/validation%20copy/validation.dart';
import 'package:bookmytask/core/widgets/common_model_sheet.dart';
import 'package:bookmytask/feature/user/model/user_model.dart';
import 'package:bookmytask/feature/user/repository/user_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'username_selection_web_modal.dart';

class SignUpWebModal extends ConsumerStatefulWidget {
  final String phoneNumber;
  final String uid;

  const SignUpWebModal({
    super.key,
    required this.phoneNumber,
    required this.uid,
  });

  @override
  ConsumerState<SignUpWebModal> createState() => _SignUpWebModalState();
}

class _SignUpWebModalState extends ConsumerState<SignUpWebModal> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleNext() async {
    if (!_formKey.currentState!.validate()) return;

    ref.read(isLoadingProvider.notifier).state = true;

    try {
      final checkEmail = await ref
          .read(userRepositoryProvider)
          .checkEmailIsRegisteredOrNot(_emailController.text.trim());

      checkEmail.fold(
        (failure) {
          ref.read(isLoadingProvider.notifier).state = false;
          Fluttertoast.showToast(
              msg: failure.message ?? 'Something went wrong');
        },
        (isEmailRegistered) {
          if (isEmailRegistered) {
            ref.read(isLoadingProvider.notifier).state = false;
            Fluttertoast.showToast(msg: 'Email already registered');
          } else {
            UserModel user = UserModel(
              id: widget.uid,
              name: _nameController.text.trim(),
              email: _emailController.text.trim(),
              phoneNumber: widget.phoneNumber.trim(),
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
              isDeleted: false,
              profileImage: '',
              userName: '',
            );
            ref.read(isLoadingProvider.notifier).state = false;
            if (mounted) {
              if (kIsWeb) {
                // Store root navigator context before popping
                final rootNavigator = Navigator.of(context, rootNavigator: true);
                final rootContext = rootNavigator.context;
                Navigator.of(context).pop();
                // Use post frame callback to ensure dialog is shown after pop completes
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (rootContext.mounted) {
                    showDialog(
                      context: rootContext,
                      builder: (context) => UsernameSelectionWebModal(user: user),
                    );
                  }
                });
              } else {
                Navigator.of(context).pop();
                context.router.push(UsernameSelectionRoute(user: user));
              }
            }
          }
        },
      );
    } catch (e) {
      ref.read(isLoadingProvider.notifier).state = false;
      Fluttertoast.showToast(msg: 'An error occurred. Please try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return CommonWebModalSheet(
      child: SizedBox(
        width: 500,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Text(
                "Hello! Looks like you're new here",
                style: appTextTheme.displayMedium?.copyWith(
                  color: AppColors.primary,
                ),
              ),
              verticalSpaceMedium,
              // Name input
              _buildTextField(
                controller: _nameController,
                hint: 'Name',
                prefixIcon: Icons.person_outline,
                validator: Validators.validateName,
              ),
              verticalSpaceRegular,
              // Email input
              _buildTextField(
                controller: _emailController,
                hint: 'Email address',
                prefixIcon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                validator: Validators.validateEmail,
              ),
              verticalSpaceMoreThanRegular,
              SizedBox(
                width: double.infinity,
                child: _NextButton(
                  onPressed: _handleNext,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData prefixIcon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          color: AppColors.thirdColor,
          fontSize: kIsWeb ? 16 : 16.sp,
        ),
        prefixIcon: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(prefixIcon, size: 22, color: AppColors.thirdColor),
            ],
          ),
        ),
        prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
      ),
    );
  }
}

class _NextButton extends ConsumerWidget {
  final VoidCallback onPressed;

  const _NextButton({required this.onPressed});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLoading = ref.watch(isLoadingProvider);

    return ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      child: isLoading
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                color: Colors.white,
              ),
            )
          : Text(
              'Next',
              style: appTextTheme.displayMedium?.copyWith(
                color: AppColors.buttonTextColor,
              ),
            ),
    );
  }
}

