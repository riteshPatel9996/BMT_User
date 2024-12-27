import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

final checkDeviceProvider = Provider<bool>((ref) {
  return kIsWeb ? false : true;
});
