import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

final checkDeviceProvider = Provider<bool>((ref) {
  return kIsWeb ? false : true;
});

class DeviceType {
  final bool isWeb;
  
  DeviceType({required this.isWeb});
}

final deviceTypeProvider = Provider<DeviceType>((ref) {
  return DeviceType(isWeb: kIsWeb);
});
