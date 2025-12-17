import 'package:auto_route/auto_route.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/constants/prefs_keys.dart';
import 'package:bookmytask/core/provider/is_loading_provider.dart';
import 'package:bookmytask/core/provider/shared_prefs_provider.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:bookmytask/feature/auth/provider/check_username_provider.dart';
import 'package:bookmytask/feature/auth/provider/login_provider.dart';
import 'package:bookmytask/feature/user/model/user_model.dart';
import 'package:bookmytask/feature/user/provider/fetch_avaialble_usernames.dart';
import 'package:bookmytask/feature/user/provider/fetch_user_provider.dart';
import 'package:bookmytask/feature/user/repository/user_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shimmer/shimmer.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/widgets/symmetric_padding.dart';
import '../../../core/utility/design_utility.dart';

@RoutePage()
class UsernameSelectionPage extends ConsumerStatefulWidget {
  const UsernameSelectionPage({Key? key, required this.user}) : super(key: key);
  final UserModel user;

  @override
  ConsumerState<UsernameSelectionPage> createState() =>
      _UsernameSelectionPageState();
}

class _UsernameSelectionPageState extends ConsumerState<UsernameSelectionPage> {
  final TextEditingController _usernameController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _isAutoValidateEnabled = true;
  Future<void> createAccount() async {
    // Enable autovalidate mode when create account button is clicked
    setState(() {
      _isAutoValidateEnabled = true;
    });

    // Check if form is valid before proceeding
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
      // Keep autovalidate mode enabled when there's an error
      setState(() {
        _isAutoValidateEnabled = true;
      });
    }, (r) async {
      await setDataInPrefs(user);
      await ref.read(authServiceProvider).login(user.id!, isSignUp: true);
      ref.invalidate(fetchCurrentUserProvider);
      ref.read(isLoadingProvider.notifier).state = false;
      context.router.replaceAll([const LocationSelectionRoute()]);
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
  void dispose() {
    _usernameController.dispose();
    super.dispose();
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
    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SymmetricPadding.horizontal(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                verticalSpaceMedium,
                Text(
                  'Hey ${widget.user.name}!\nLet\'s also have a cool\nusername for you',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                verticalSpaceMedium,
                _buildTextField(
                    isLoading, isUserName, _usernameController.text.trim()),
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
                const Spacer(),
                ElevatedButton(
                  onPressed: () async {
                    await createAccount();
                  },
                  child: isLoader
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
      ),
    );
  }

  Widget _buildTextField(bool isLoading, bool? isUserName, String username) {
    return TextFormField(
      onChanged: (value) {
        // Future.delayed(const Duration(seconds: 2));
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
