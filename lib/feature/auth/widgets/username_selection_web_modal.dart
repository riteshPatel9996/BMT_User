import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/constants/prefs_keys.dart';
import 'package:bookmytask/core/provider/is_loading_provider.dart';
import 'package:bookmytask/core/provider/shared_prefs_provider.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/common_model_sheet.dart';
import 'package:bookmytask/feature/auth/provider/check_username_provider.dart';
import 'package:bookmytask/feature/auth/provider/login_provider.dart';
import 'package:bookmytask/feature/user/model/user_model.dart';
import 'package:bookmytask/feature/user/provider/fetch_avaialble_usernames.dart';
import 'package:bookmytask/feature/user/provider/fetch_user_provider.dart';
import 'package:bookmytask/feature/user/repository/user_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shimmer/shimmer.dart';
import 'location_selection_web_modal.dart';

class UsernameSelectionWebModal extends ConsumerStatefulWidget {
  final UserModel user;

  const UsernameSelectionWebModal({
    super.key,
    required this.user,
  });

  @override
  ConsumerState<UsernameSelectionWebModal> createState() =>
      _UsernameSelectionWebModalState();
}

class _UsernameSelectionWebModalState
    extends ConsumerState<UsernameSelectionWebModal> {
  final TextEditingController _usernameController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _isAutoValidateEnabled = true;

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  Future<void> createAccount() async {
    setState(() {
      _isAutoValidateEnabled = true;
    });

    if (!_formKey.currentState!.validate()) {
      return;
    }

    ref.read(isLoadingProvider.notifier).state = true;
    final user =
        widget.user.copyWith(userName: _usernameController.text.trim());
    final res = await ref.read(userRepositoryProvider).saveUser(user);
    res.fold((l) {
      Fluttertoast.showToast(msg: l.message ?? 'Something went wrong');
      ref.read(isLoadingProvider.notifier).state = false;
      setState(() {
        _isAutoValidateEnabled = true;
      });
    }, (r) async {
      await setDataInPrefs(user);
      await ref.read(authServiceProvider).login(user.id!, isSignUp: true);
      ref.invalidate(fetchCurrentUserProvider);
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
                builder: (context) => const LocationSelectionWebModal(),
              );
            }
          });
        } else {
          Navigator.of(context).pop();
          context.router.replaceAll([const LocationSelectionRoute()]);
        }
      }
    });
  }

  Future<void> setDataInPrefs(UserModel user) async {
    ref.read(prefsProvider).setBool(PrefKeys.isLoggedIn, true);
    ref.read(prefsProvider).setString(PrefKeys.userId, user.id!);
    ref
        .read(prefsProvider)
        .setString(PrefKeys.userPhoneNumber, user.phoneNumber ?? "");
    ref.read(prefsProvider).setString(PrefKeys.userFullName, user.name ?? "");
    ref.read(prefsProvider).setString(PrefKeys.email, user.email ?? "");
  }

  @override
  Widget build(BuildContext context) {
    final checkUserName =
        ref.watch(checkUserNameProvider(_usernameController.text.trim()));
    bool isLoading = checkUserName.isLoading;
    bool? isUserName = checkUserName.value;
    final fetchAvaialbleUsernames = ref.watch(
        fetchAvaialbleUsernamesProvider(widget.user.name!.split(' ').first));
    final isLoader = ref.watch(isLoadingProvider);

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
                'Hey ${widget.user.name}!\nLet\'s also have a cool\nusername for you',
                style: appTextTheme.displayMedium?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              verticalSpaceMedium,
              _buildTextField(isLoading, isUserName, _usernameController.text.trim()),
              verticalSpaceRegular,
              Text(
                'Suggested usernames:',
                style: appTextTheme.headlineSmall,
              ),
              verticalSpaceSmall,
              fetchAvaialbleUsernames.when(
                data: (data) => Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: data
                      .map((username) => _buildUsernameChip(username))
                      .toList(),
                ),
                error: (error, stackTrace) => Text('Error: $error'),
                loading: () => _buildShimmerLoading(),
              ),
              verticalSpaceMoreThanRegular,
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isLoader ? null : () async {
                    await createAccount();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: isLoader
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                          ))
                      : Text(
                          'Next',
                          style: appTextTheme.displayMedium?.copyWith(
                            color: AppColors.buttonTextColor,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(bool isLoading, bool? isUserName, String username) {
    return TextFormField(
      onChanged: (value) {
        ref.invalidate(checkUserNameProvider(username));
      },
      validator: (value) {
        if (value == null || value.isEmpty) {
          return "Username should not be empty";
        } else if (value.length < 3) {
          return "Username should be more than 3 characters";
        } else if (isUserName ?? false) {
          return 'Username is not available';
        }
        return null;
      },
      controller: _usernameController,
      autovalidateMode: _isAutoValidateEnabled
          ? AutovalidateMode.always
          : AutovalidateMode.disabled,
      decoration: InputDecoration(
        hintText: 'Username',
        prefixIcon: const _InputPrefix(),
        suffix: isLoading
            ? const SizedBox(
                height: 15, width: 15, child: CircularProgressIndicator())
            : const SizedBox(),
        prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
      ),
    );
  }

  Widget _buildUsernameChip(String username) {
    return InkWell(
      onTap: () {
        _usernameController.text = username;
        ref.invalidate(checkUserNameProvider);
      },
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.thirdColor, width: 1.2),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          username,
          style: appTextTheme.headlineSmall?.copyWith(fontSize: kIsWeb ? 12 : 12.sp),
        ),
      ),
    );
  }

  Widget _buildShimmerLoading() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: List.generate(
        6,
        (index) => Shimmer.fromColors(
          baseColor: Colors.grey[300]!,
          highlightColor: Colors.grey[100]!,
          child: Container(
            width: 80,
            height: 32,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
      ),
    );
  }
}

class _InputPrefix extends StatelessWidget {
  const _InputPrefix();
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: SvgPicture.asset(
        SvgPaths.alternateEmail,
      ),
    );
  }
}

