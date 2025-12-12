class LoginApiRequest {
  final String installationId;
  final String platform;
  final String fcmToken;
  final String appId;
  final String appVersion;
  final String osVersion;
  final String deviceModel;
  final String locale;
  final String userId;
  final String userType;

  LoginApiRequest({
    required this.installationId,
    required this.platform,
    required this.fcmToken,
    required this.appId,
    required this.appVersion,
    required this.osVersion,
    required this.deviceModel,
    required this.locale,
    required this.userId,
    required this.userType,
  });

  Map<String, dynamic> toJson() => {
    "installation_id": installationId,
    "platform": platform,
    "fcm_token": fcmToken,
    "app_id": appId,
    "app_version": appVersion,
    "os_version": osVersion,
    "device_model": deviceModel,
    "locale": locale,
    "user_id": userId,
    "user_type": userType,
  };
}

class RegisterApiRequest {
  final String installationId;
  final String platform;
  final String fcmToken;
  final String appId;
  final String appVersion;
  final String osVersion;
  final String deviceModel;
  final String locale;
  final String userId;
  final String? referralCode;

  RegisterApiRequest({
    required this.installationId,
    required this.platform,
    required this.fcmToken,
    required this.appId,
    required this.appVersion,
    required this.osVersion,
    required this.deviceModel,
    required this.locale,
    required this.userId,
    this.referralCode,
  });

  Map<String, dynamic> toJson() => {
    "installation_id": installationId,
    "platform": platform,
    "fcm_token": fcmToken,
    "app_id": appId,
    "app_version": appVersion,
    "os_version": osVersion,
    "device_model": deviceModel,
    "locale": locale,
    "user_id": userId,
    "referral_code": referralCode,
  };
}