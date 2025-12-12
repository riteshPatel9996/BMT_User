import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/home_data_model.dart';
import '../repositories/home_repository.dart';

final homeDataProvider = FutureProvider.autoDispose<HomeDataModel>((ref) async {
  final repository = ref.watch(homeRepositoryProvider);
  final result = await repository.getHomepageData();

  return result.fold(
        (failure) {
      debugPrint('Home Data Provider Error: ${failure.message}');
      throw failure;
    },
        (homeData) => homeData,
  );
});