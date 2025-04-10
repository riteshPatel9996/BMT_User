import 'package:bookmytask/feature/task/model/service_note_model.dart';
import 'package:bookmytask/feature/task/repository/task_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final serviceNotesProvider =
    FutureProvider<List<ServiceNoteModel>>((ref) async {
  final result = await ref.watch(taskRepositoryProvider).fetchServiceNotes();
  return result.fold(
    (failure) => throw Exception(failure.message),
    (data) => data,
  );
});
