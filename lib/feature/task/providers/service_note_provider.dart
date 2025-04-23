import 'package:bookmytask/feature/task/model/service_note_model.dart';
import 'package:bookmytask/feature/task/repository/task_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final serviceNotesProvider =
    FutureProvider.family<List<ServiceNoteModel>,int>((ref,serviceId) async {
  final result = await ref.watch(taskRepositoryProvider).fetchServiceNotes(serviceId);
  return result.fold(
    (failure) => throw Exception(failure.message),
    (data) => data,
  );
});
