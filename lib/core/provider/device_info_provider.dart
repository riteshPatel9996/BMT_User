import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/device_info_service.dart';

final deviceInfoServiceProvider = Provider<DeviceInfoService>((ref) {
  return DeviceInfoService.instance;
});
