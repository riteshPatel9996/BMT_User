import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/app_utiles.dart';
import 'package:bookmytask/core/widgets/symmetric_padding.dart';
import 'package:bookmytask/feature/auth/repository/auth_repository.dart';
import 'package:bookmytask/feature/auth/model/login_request.dart';
import 'package:bookmytask/feature/auth/screens/location_selection_page.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/constants/prefs_keys.dart';
import '../../../core/provider/shared_prefs_provider.dart';
import '../../../core/provider/device_info_provider.dart';
import '../../../core/utility/design_utility.dart';

//this is a dummy screen we need to change this to otp less
@RoutePage()
class EmailLoginPage extends ConsumerStatefulWidget {
  const EmailLoginPage({super.key});

  @override
  ConsumerState<EmailLoginPage> createState() => _EmailLoginScreenState();
}

class _EmailLoginScreenState extends ConsumerState<EmailLoginPage> {
  final _formKey = GlobalKey<FormState>();
  bool _obscurePassword = true;
  final ValueNotifier<bool> _isLoading = ValueNotifier<bool>(false);
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SymmetricPadding(
          child: Center(
            child: SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: kIsWeb ? _buildWebLayout() : _buildLoginForm(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void login() async {
    if (_formKey.currentState!.validate()) {
      _isLoading.value = true;
      final res = await ref.read(authRepositoryProvider).signInWithEmail(
            email: _emailController.text.trim(),
            password: _passwordController.text.trim(),
          );
      res.fold((l) {
        _isLoading.value = false;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error when try to login ${l.toString()}"),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }, (r) async {
        // Store user ID only - Supabase handles session automatically
        await ref.read(prefsProvider).setString(PrefKeys.userId, r.user!.id);

        // Call loginApiRequest for notification setup
        try {
          final deviceInfoService = ref.read(deviceInfoServiceProvider);
          final deviceInfo =
              await deviceInfoService.getDeviceInfoForLogin(r.user!.id);

          // Create LoginApiRequest and call the API
          final loginRequest = LoginApiRequest(
            installationId: deviceInfo['installation_id']!,
            platform: deviceInfo['platform']!,
            fcmToken: deviceInfo['fcm_token']!,
            appId: deviceInfo['app_id']!,
            appVersion: deviceInfo['app_version']!,
            osVersion: deviceInfo['os_version']!,
            deviceModel: deviceInfo['device_model']!,
            locale: deviceInfo['locale']!,
            userId: deviceInfo['user_id']!,
            userType: deviceInfo['user_type']!,
          );

          // Call the login API request
          final loginApiResult = await ref
              .read(authRepositoryProvider)
              .loginApiRequest(loginRequest);
          loginApiResult.fold(
            (failure) {
              if (kDebugMode) {
                print('Login API request failed: ${failure.message}');
              }
            },
            (userId) {
              if (kDebugMode) {
                print('Login API request successful for user: $userId');
              }
            },
          );
        } catch (e) {
          if (kDebugMode) {
            print('Error calling login API request: $e');
          }
        }

        // Debug: Print session info
        if (kDebugMode) {
          final session = r.session;
          if (session != null) {
            print(
                'Login successful - Session expires at: ${DateTime.fromMillisecondsSinceEpoch((session.expiresAt ?? 0) * 1000)}');
            print('Current time: ${DateTime.now()}');
          }
        }

        // Set loading to false only after all operations complete
        _isLoading.value = false;

        if (kIsWeb) {
          context.router.replace(const HomeRoute());
        } else {
          context.router.push(BottomNavBarRoute(currentIndex: 0));
        }
      });
    }
  }

  Widget _buildWebLayout() {
    final screenWidth = MediaQuery.of(context).size.width;
    return Container(
      constraints: const BoxConstraints(maxWidth: 800),
      child: _buildLoginForm(),
    );
  }

  Widget _buildLoginForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        SvgPicture.asset(
          SvgPaths.bookMyTask,
          height: 80,
        ),
        verticalSpaceSmall,
        Text(
          'Sign in to continue',
          style: appTextTheme.bodyLarge?.copyWith(color: Colors.grey),
        ),
        verticalSpaceLarge,
        Container(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Column(
            children: [
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  hintText: 'Enter Email',
                  hintStyle: TextStyle(
                    color: Colors.grey[400],
                    fontSize: 16,
                  ),
                  prefixIcon: const Icon(Icons.email),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 16),
                ),
                validator: (value) => AppUtils.emailValidation(value),
              ),
              verticalSpaceRegular,
              TextFormField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                keyboardType: TextInputType.visiblePassword,
                decoration: InputDecoration(
                  hintText: 'Enter Password',
                  hintStyle: TextStyle(
                    color: Colors.grey[400],
                    fontSize: 16,
                  ),
                  prefixIcon: const Icon(Icons.lock),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 16),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your password';
                  }
                  return null;
                },
              ),
              verticalSpaceRegular,
              ValueListenableBuilder<bool>(
                  valueListenable: _isLoading,
                  builder: (context, isLoading, _) {
                    return SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                            onPressed: isLoading ? null : login,
                            child: isLoading
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2.0,
                                    ),
                                  )
                                : const Text(
                                    'Continue',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  )));
                  }),
            ],
          ),
        ),
        verticalSpaceRegular,
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Don\'t have an account?',
              style: TextStyle(
                color: Colors.grey[600],
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const LocationSelectionPage()));
              },
              child: Text(
                'Sign Up',
                style: TextStyle(
                  color: Theme.of(context).primaryColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        verticalSpaceRegular,
        TextButton(
          onPressed: () {
            context.router.push(LoginRoute());
          },
          child: Text('Otp testing'),
        ),
      ],
    );
  }
}
