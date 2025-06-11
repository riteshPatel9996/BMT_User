class AuthFailure {
  final String code;
  final String message;

  AuthFailure(this.code, this.message);

  // Factory method to create a Failure instance based on the error code
  factory AuthFailure.fromCode(String errorCode) {
    switch (errorCode) {
      case 'anonymous_provider_disabled':
        return AuthFailure(errorCode, 'Anonymous sign-ins are disabled.');
      case 'bad_code_verifier':
        return AuthFailure(errorCode, 'Verification code is incorrect. Please try again.');
      case 'bad_json':
        return AuthFailure(errorCode,
            'Invalid JSON data provided. Please check the request format.');
      case 'bad_jwt':
        return AuthFailure(
            errorCode, 'Authentication failed. Please sign in again.');
      case 'bad_oauth_callback':
        return AuthFailure(errorCode,
            'OAuth callback is invalid. Please try signing in again.');
      case 'bad_oauth_state':
        return AuthFailure(errorCode,
            'OAuth state is incorrect. Please try signing in again.');
      case 'captcha_failed':
        return AuthFailure(
            errorCode, 'Captcha verification failed. Please try again.');
      case 'conflict':
        return AuthFailure(
            errorCode, 'A conflict occurred. Please try again later.');
      case 'email_address_not_authorized':
        return AuthFailure(
            errorCode, 'Email address is not authorized for this action.');
      case 'email_conflict_identity_not_deletable':
        return AuthFailure(errorCode, 'This email is already linked to another account.');
      case 'email_exists':
        return AuthFailure(
            errorCode, 'This email address is already registered.');
      case 'email_not_confirmed':
        return AuthFailure(
            errorCode, 'Please confirm your email address before signing in.');
      case 'email_provider_disabled':
        return AuthFailure(
            errorCode, 'Signups using email are currently disabled.');
      case 'flow_state_expired':
      case 'flow_state_not_found':
        return AuthFailure(errorCode, 'Session expired. Please sign in again.');
      case 'hook_payload_over_size_limit':
        return AuthFailure(errorCode, 'Request payload size is too large.');
      case 'hook_timeout':
      case 'hook_timeout_after_retry':
        return AuthFailure(
            errorCode, 'Request timed out. Please try again later.');
      case 'identity_already_exists':
        return AuthFailure(
            errorCode, 'This identity is already linked to a user.');
      case 'identity_not_found':
        return AuthFailure(errorCode, 'The requested identity does not exist.');
      case 'insufficient_aal':
        return AuthFailure(
            errorCode, 'Please complete additional authentication steps.');
      case 'invite_not_found':
        return AuthFailure(
            errorCode, 'The invite link has expired or is invalid.');
      case 'invalid_credentials':
        return AuthFailure(
            errorCode, 'Incorrect login credentials. Please try again.');
      case 'manual_linking_disabled':
        return AuthFailure(
            errorCode, 'Linking accounts manually is not allowed.');
      case 'mfa_challenge_expired':
        return AuthFailure(
            errorCode, 'MFA challenge expired. Request a new one.');
      case 'mfa_factor_name_conflict':
        return AuthFailure(
            errorCode, 'MFA factor name conflict. Choose a different name.');
      case 'mfa_factor_not_found':
        return AuthFailure(
            errorCode, 'MFA factor not found. Please enroll again.');
      case 'mfa_ip_address_mismatch':
        return AuthFailure(
            errorCode, 'IP address mismatch during MFA enrollment.');
      case 'mfa_verification_failed':
        return AuthFailure(errorCode, 'Incorrect MFA code. Please try again.');
      case 'mfa_verification_rejected':
        return AuthFailure(
            errorCode, 'MFA verification rejected. Please contact support.');
      case 'mfa_verified_factor_exists':
        return AuthFailure(errorCode,
            'A verified phone factor already exists. Please remove it first.');
      case 'mfa_totp_enroll_disabled':
      case 'mfa_totp_verify_disabled':
        return AuthFailure(
            errorCode, 'TOTP MFA is disabled. Contact support for help.');
      case 'mfa_phone_enroll_disabled':
      case 'mfa_phone_verify_disabled':
        return AuthFailure(
            errorCode, 'Phone MFA is disabled. Contact support for help.');
      case 'no_authorization':
        return AuthFailure(
            errorCode, 'Authorization is required for this request.');
      case 'not_admin':
        return AuthFailure(
            errorCode, 'Admin privileges are required to perform this action.');
      case 'oauth_provider_not_supported':
        return AuthFailure(errorCode, 'OAuth provider is not supported.');
      case 'otp_disabled':
        return AuthFailure(
            errorCode, 'Sign-in using OTPs is currently disabled.');
      case 'otp_expired':
        return AuthFailure(
            errorCode, 'OTP has expired. Please request a new one.');
      case 'over_email_send_rate_limit':
        return AuthFailure(
            errorCode, 'Too many emails sent. Please wait and try again.');
      case 'over_request_rate_limit':
        return AuthFailure(
            errorCode, 'Too many requests. Please wait and try again.');
      case 'over_sms_send_rate_limit':
        return AuthFailure(errorCode,
            'Too many SMS messages sent. Please wait and try again.');
      case 'phone_exists':
        return AuthFailure(
            errorCode, 'This phone number is already registered.');
      case 'phone_not_confirmed':
        return AuthFailure(
            errorCode, 'Please confirm your phone number before signing in.');
      case 'phone_provider_disabled':
        return AuthFailure(
            errorCode, 'Signups using phone numbers are currently disabled.');
      case 'provider_disabled':
        return AuthFailure(
            errorCode, 'This OAuth provider is currently disabled.');
      case 'provider_email_needs_verification':
        return AuthFailure(errorCode,
            'Email verification is required. Please check your inbox.');
      case 'reauthentication_needed':
        return AuthFailure(
            errorCode, 'Reauthentication is required to continue.');
      case 'reauthentication_not_valid':
        return AuthFailure(
            errorCode, 'Reauthentication failed. Please try again.');
      case 'request_timeout':
        return AuthFailure(
            errorCode, 'The request timed out. Please try again later.');
      case 'same_password':
        return AuthFailure(errorCode,
            'Please use a new password that is different from the current one.');
      case 'saml_assertion_no_email':
      case 'saml_assertion_no_user_id':
        return AuthFailure(
            errorCode, 'SAML sign-in failed. Please contact support.');
      case 'saml_entity_id_mismatch':
        return AuthFailure(
            errorCode, 'SAML entity ID mismatch. Contact support for help.');
      case 'saml_idp_already_exists':
      case 'saml_idp_not_found':
        return AuthFailure(errorCode,
            'SAML identity provider issue. Contact support for help.');
      case 'saml_metadata_fetch_failed':
        return AuthFailure(
            errorCode, 'Failed to fetch SAML metadata. Contact support.');
      case 'saml_provider_disabled':
        return AuthFailure(errorCode, 'SAML SSO is disabled. Contact support.');
      case 'saml_relay_state_expired':
      case 'saml_relay_state_not_found':
        return AuthFailure(
            errorCode, 'SAML session expired. Please sign in again.');
      case 'session_not_found':
        return AuthFailure(
            errorCode, 'Session not found. Please sign in again.');
      case 'signup_disabled':
        return AuthFailure(errorCode, 'Sign-ups are currently disabled.');
      case 'single_identity_not_deletable':
        return AuthFailure(errorCode,
            'You cannot delete the only identity associated with this account.');
      case 'sms_send_failed':
        return AuthFailure(errorCode, 'Failed to send SMS. Please try again.');
      case 'sso_domain_already_exists':
        return AuthFailure(
            errorCode, 'An SSO domain already exists for this provider.');
      case 'sso_provider_not_found':
        return AuthFailure(
            errorCode, 'SSO provider not found. Please check your details.');
      case 'too_many_enrolled_mfa_factors':
        return AuthFailure(errorCode,
            'Too many enrolled MFA factors. Remove one to continue.');
      case 'unexpected_audience':
        return AuthFailure(errorCode, 'Unexpected audience in the request.');
      case 'unexpected_failure':
        return AuthFailure(
            errorCode, 'An unexpected error occurred. Please try again later.');
      case 'user_already_exists':
        return AuthFailure(
            errorCode, 'A user with these details already exists.');
      case 'user_banned':
        return AuthFailure(errorCode, 'This account is currently banned.');
      case 'user_not_found':
        return AuthFailure(
            errorCode, 'User not found. Please check your details.');
      case 'user_sso_managed':
        return AuthFailure(errorCode,
            'This user is managed via SSO and cannot be updated directly.');
      case 'validation_failed':
        return AuthFailure(errorCode,
            'Invalid input. Please check your details and try again.');
      case 'weak_password':
        return AuthFailure(errorCode,
            'Your password is too weak. Please choose a stronger one.');
      default:
        return AuthFailure(
            errorCode, 'An unknown error occurred. Please try again.');
    }
  }
  @override
  String toString() {
    return message; // Ensure it returns just the message if this is used somewhere.
  }
}
