import 'package:bookmytask/feature/task/models/faq_model.dart';
import 'package:bookmytask/feature/task/repositories/task_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final faqProvider =
    FutureProvider.family<List<FaqModel>, int>((ref, serviceId) async {
  final result = await ref.watch(taskRepositoryProvider).fetchFAQById(
        serviceId,
      );
  return result.fold(
    (f) {
      if (f.errorCode == 404) {
        return <FaqModel>[];
      }
      throw Exception(f.message);
    },
    (r) => r,
  );
});