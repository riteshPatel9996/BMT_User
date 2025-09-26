import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final selectedDiscountedCategoryProvider = StateProvider<int?>((ref) {
  return null;
});

final selectedDiscountedCategoryIconAndName =
    StateProvider<Map<String, dynamic>?>((ref) {
  return {
    'icon': Icons.clear_all,
    'name': "All",
  };
});
