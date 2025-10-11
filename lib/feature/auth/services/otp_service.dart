import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/provider/is_loading_provider.dart';
import '../repository/auth_repository.dart';
import '../services/otp_error_handler.dart';

class OtpService {
  final Ref ref;
  final AuthRepository authRepository;

  OtpService(this.ref, this.authRepository);

  /// Sends OTP to the given phone number
  Future<bool> sendOtp(String phoneNumber, {bool resend = false}) async {
    ref.read(isLoadingProvider.notifier).state = true;

    try {
      final result = await authRepository.sendOtp(phoneNumber, resend: resend);

      return result.fold(
        (failure) {
          ref.read(isLoadingProvider.notifier).state = false;
          OtpErrorHandler.handleSendOtpError(failure);
          return false;
        },
        (success) {
          ref.read(isLoadingProvider.notifier).state = false;
          OtpErrorHandler.showOtpSuccess('send');
          return true;
        },
      );
    } catch (e) {
      ref.read(isLoadingProvider.notifier).state = false;
      OtpErrorHandler.showGenericError();
      return false;
    }
  }

  /// Verifies the OTP for the given phone number
  Future<bool> verifyOtp(String phoneNumber, String otp) async {
    ref.read(isLoadingProvider.notifier).state = true;

    try {
      final result = await authRepository.verifyOtp(phoneNumber, otp);

      return result.fold(
        (failure) {
          ref.read(isLoadingProvider.notifier).state = false;
          OtpErrorHandler.handleVerifyOtpError(failure);
          return false;
        },
        (success) {
          ref.read(isLoadingProvider.notifier).state = false;
          OtpErrorHandler.showOtpSuccess('verify');
          return true;
        },
      );
    } catch (e) {
      ref.read(isLoadingProvider.notifier).state = false;
      OtpErrorHandler.showGenericError();
      return false;
    }
  }

  /// Validates OTP input
  bool validateOtp(String otp, int expectedLength) {
    if (otp.trim().length != expectedLength) {
      OtpErrorHandler.showValidationError(
          "Please enter a valid $expectedLength-digit OTP");
      return false;
    }
    return true;
  }
}

/// Provider for OtpService
final otpServiceProvider = Provider<OtpService>((ref) {
  return OtpService(ref, ref.watch(authRepositoryProvider));
});
