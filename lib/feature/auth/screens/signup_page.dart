import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/provider/is_loading_provider.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/validation%20copy/validation.dart';
import 'package:bookmytask/core/widgets/symmetric_padding.dart';
import 'package:bookmytask/feature/user/model/user_model.dart';
import 'package:bookmytask/feature/user/repository/user_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:uuid/uuid.dart';
import '../../../core/theme/app_colors.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

@RoutePage()
class SignUpPage extends ConsumerStatefulWidget {
  const SignUpPage({super.key, required this.phoneNumber, required this.uid});
  final String phoneNumber;
  final String uid;
  @override
  ConsumerState<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends ConsumerState<SignUpPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(isLoadingProvider);
    return Scaffold(
        body: SafeArea(
      child: SymmetricPadding.horizontal(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              verticalSpaceMedium,
              Text("Hello! Looks like you're\nnew here",
                  style: appTextTheme.titleLarge),
              verticalSpaceMedium,
              _buildTextField(
                controller: _nameController,
                hint: 'Name',
                prefixIcon: Icons.person_outline,
                validator: Validators.validateName,
              ),
              verticalSpaceRegular,
              _buildTextField(
                controller: _emailController,
                hint: 'Email address',
                prefixIcon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                validator: Validators.validateEmail,
              ),
              const Spacer(),
              ElevatedButton(
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    ref.read(isLoadingProvider.notifier).state = true;
                    final checkEmail = await ref
                        .read(userRepositoryProvider)
                        .checkEmailIsRegisteredOrNot(
                            _emailController.text.trim());
                    checkEmail.fold((l) {
                      Fluttertoast.showToast(
                          msg: l.message ?? 'Something went wrong');
                      ref.read(isLoadingProvider.notifier).state = false;
                    }, (isEmailRegistered) {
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
                          // isActive: true,
                          profileImage: '',
                          userName: '',
                          // firebaseTokens: []
                        );
                        ref.read(isLoadingProvider.notifier).state = false;
                        context.router.push(UsernameSelectionRoute(user: user));
                      }
                    });
                  }
                },
                child: isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                        ))
                    : Text('Next', style: appTextTheme.bodyMedium),
              ),
              verticalSpaceRegular,
            ],
          ),
        ),
      ),
    ));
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
        prefixIcon: _InputPrefix(prefixIcon: prefixIcon),
        prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
      ),
    );
  }
}

class _InputPrefix extends StatelessWidget {
  const _InputPrefix({
    required this.prefixIcon,
  });
  final IconData prefixIcon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(prefixIcon,size: 22, color: AppColors.thirdColor),
        ],
      ),
    );
  }
}
