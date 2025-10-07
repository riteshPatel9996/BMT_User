import 'package:fluttertoast/fluttertoast.dart';
import '../../../core/exceptions/failure.dart';

class OtpErrorHandler {
  static const int _defaultRetrySeconds = 45;

  /// Handles OTP send errors and shows appropriate user messages
  static void handleSendOtpError(Failure failure) {
    String message;

    switch (failure.errorCode) {
      case 409:
        // OTP already sent
        final retrySeconds =
            _extractRetrySeconds(failure.message) ?? _defaultRetrySeconds;
        message =
            "OTP already sent. Please wait $retrySeconds seconds before requesting again.";
        break;
      case 429:
        // Rate limited
        int retrySeconds = _defaultRetrySeconds;
        if (failure.message == 'resend_rate_limited') {
          retrySeconds = _defaultRetrySeconds;
        } else {
          retrySeconds =
              _extractRetrySeconds(failure.message) ?? _defaultRetrySeconds;
        }
        message =
            "Please wait $retrySeconds seconds before requesting a new OTP.";
        break;
      case 502:
        // SMS failed
        message =
            "SMS service temporarily unavailable. Please try again later.";
        break;
      default:
        message = failure.message ?? "Failed to send OTP. Please try again.";
    }
    if (failure.message == 'resend_rate_limited') {
      message = "Please wait 45 seconds before requesting a new OTP.";
    }
    _showToast(message, Toast.LENGTH_LONG);
  }

  /// Handles OTP verification errors and shows appropriate user messages
  static void handleVerifyOtpError(Failure failure) {
    String message;

    switch (failure.errorCode) {
      case 400:
        message = _getVerificationErrorMessage(failure.message);
        break;
      case 429:
        message = "Too many attempts. Please wait before trying again.";
        break;
      case 1:
        message = _getVerificationErrorMessage(failure.message);
        break;
      default:
        message =
            failure.message ?? "OTP verification failed. Please try again.";
    }

    _showToast(message, Toast.LENGTH_LONG);
  }

  /// Shows success message for OTP operations
  static void showOtpSuccess(String operation) {
    final message = operation == 'send'
        ? "OTP sent successfully!"
        : "OTP verified successfully!";
    _showToast(message, Toast.LENGTH_SHORT);
  }

  /// Shows generic error message
  static void showGenericError() {
    _showToast("An error occurred. Please try again.", Toast.LENGTH_LONG);
  }

  /// Shows validation error for OTP input
  static void showValidationError(String message) {
    _showToast(message, Toast.LENGTH_SHORT);
  }

  /// Private method to extract retry seconds from error message
  static int? _extractRetrySeconds(String? message) {
    if (message == null) return null;
    final retryMatch = RegExp(r'Retry in (\d+) seconds').firstMatch(message);
    return retryMatch != null ? int.parse(retryMatch.group(1)!) : null;
  }

  /// Private method to get specific verification error messages
  static String _getVerificationErrorMessage(String? error) {
    switch (error) {
      case 'otp_not_found':
        return "OTP not found. Please request a new OTP.";
      case 'invalid_otp':
        return "Invalid OTP. Please check and try again.";
      case 'otp_expired':
        return "OTP has expired. Please request a new OTP.";
      default:
        return "Invalid request. Please try again.";
    }
  }

  /// Private method to show toast messages
  static void _showToast(String message, Toast toastLength) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: toastLength,
    );
  }
}

/// Extension on Failure to provide OTP-specific error handling
extension OtpFailureExtension on Failure {
  /// Checks if this is an OTP-related error
  bool get isOtpError {
    return errorCode == 400 ||
        errorCode == 409 ||
        errorCode == 429 ||
        errorCode == 502;
  }

  /// Gets user-friendly message for OTP errors
  String get otpErrorMessage {
    if (!isOtpError) return message ?? "Unknown error occurred";

    switch (errorCode) {
      case 400:
        return OtpErrorHandler._getVerificationErrorMessage(message);
      case 409:
        final retrySeconds =
            OtpErrorHandler._extractRetrySeconds(message) ?? 45;
        return "OTP already sent. Please wait $retrySeconds seconds before requesting again.";
      case 429:
        int retrySeconds = 45;
        if (message == 'resend_rate_limited') {
          retrySeconds = 45;
        } else {
          retrySeconds = OtpErrorHandler._extractRetrySeconds(message) ?? 45;
        }
        return "Please wait $retrySeconds seconds before requesting a new OTP.";
      case 502:
        return "SMS service temporarily unavailable. Please try again later.";
      default:
        return message ?? "OTP operation failed. Please try again.";
    }
  }
}
