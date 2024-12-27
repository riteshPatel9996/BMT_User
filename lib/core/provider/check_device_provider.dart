import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

final checkDeviceProvider = Provider<bool>((ref) {
  // Use screen width to determine if it's a mobile device
  // This is a web-safe approach
  return kIsWeb ? false : true; // Default to mobile for non-web platforms
});
