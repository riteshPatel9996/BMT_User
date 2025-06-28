import 'package:bookmytask/feature/task/models/option.dart';
import 'package:bookmytask/feature/task/models/question.dart';
import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:bookmytask/feature/task/models/user_package.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/prefs_keys.dart';
import '../../../core/provider/shared_prefs_provider.dart';
import '../repositories/task_repository.dart';

final initialQuestionProvider = FutureProvider.autoDispose.family<QuestionModel, int>((ref, serviceId) async {
  final repository = ref.watch(taskRepositoryProvider);
  final result = await repository.getInitialQuestion(serviceId);
  return result.fold(
        (failure) => throw Exception(failure.message),
        (question) {
      // Initialize history with first question
      ref.read(questionHistoryProvider.notifier).state = [question];
      return question;
    },
  );
});

final questionOptionsProvider = FutureProvider.autoDispose.family<List<OptionModel>, (int,bool)>((ref, args) async {
  final repository = ref.watch(taskRepositoryProvider);
  final userId = ref.read(prefsProvider).getString(PrefKeys.userId);
  final result = await repository.getQuestionOptions(args.$1,userId!,args.$2);
  return result.fold(
        (failure) => throw Exception(failure.message),
        (options) => options,
  );
});

class OptionSelectionData {
  final int optionId;
  final num? price;
  final int? quantity;
  final OptionType type;

  const OptionSelectionData({
    required this.optionId,
    this.price,
    this.quantity,
    required this.type,
  });
}

final selectedOptionsProvider = StateProvider.autoDispose<Map<int, OptionSelectionData>>((ref) => {});

final questionHistoryProvider = StateProvider.autoDispose<List<QuestionModel>>((ref) => []);
final currentQuestionIndexProvider = StateProvider.autoDispose<int>((ref) => 0);

final nextQuestionsProvider = FutureProvider.autoDispose.family<List<QuestionModel>, ({
int serviceId,
int parentQuestionId,
int parentOptionId,
OptionType? optionType,
})>((ref, params) async {
  // Don't fetch next questions for REDIRECT type
  if (params.optionType == OptionType.REDIRECT) {
    return [];
  }

  final repository = ref.watch(taskRepositoryProvider);
  final result = await repository.getNextQuestions(
    params.serviceId,
    params.parentQuestionId,
    params.parentOptionId,
  );

  return result.fold(
        (failure) => throw Exception(failure.message),
        (questions) => questions,
  );
});

final totalPriceProvider = Provider.autoDispose<num>((ref) {
  final selectedOptions = ref.watch(selectedOptionsProvider);

  return selectedOptions.values.fold(0, (total, selection) {
    switch (selection.type) {
      case OptionType.COUNTER:
        return total + (selection.price ?? 0);
      case OptionType.ZERO_PRICED:
        return total + 150; // inspection price
      case OptionType.REDIRECT:
        return total;
      case OptionType.SELECTION:
      default:
        return total + (selection.price ?? 0);
    }
  });
});

final isQuestionnaireCompleteProvider = Provider.autoDispose<AsyncValue<bool>>((ref) {
  final currentIndex = ref.watch(currentQuestionIndexProvider);
  final history = ref.watch(questionHistoryProvider);
  final selectedOptions = ref.watch(selectedOptionsProvider);

  if (history.isEmpty || currentIndex >= history.length) {
    return const AsyncValue.data(false);
  }

  final currentQuestion = history[currentIndex];
  final selectedOption = selectedOptions[currentQuestion.id];

  // If no option is selected for current question, we're not complete
  if (selectedOption == null) {
    return const AsyncValue.data(false);
  }

  // For REDIRECT type, we're complete immediately
  if (selectedOption.type == OptionType.REDIRECT) {
    return const AsyncValue.data(true);
  }

  final nextQuestionsAsync = ref.watch(nextQuestionsProvider((
  serviceId: currentQuestion.serviceId ?? -999,
  parentQuestionId: currentQuestion.id ?? -999,
  parentOptionId: selectedOption.optionId,
  optionType: selectedOption.type,
  )));

  return nextQuestionsAsync.whenData((questions) => questions.isEmpty);
});

final linkedServiceProvider = FutureProvider.autoDispose.family<ServiceModel, int>((ref, serviceId) async {
  final repository = ref.watch(taskRepositoryProvider);
  final result = await repository.getServiceById(serviceId);
  return result.fold(
        (failure) => throw Exception(failure.message),
        (service) => service,
  );
});


final fetchServiceIdForPackageProvider =
FutureProvider.family<int, int>((ref, packageId) async {
  final result = await ref
      .watch(taskRepositoryProvider)
      .getServiceIdByPackageId(packageId);
  return result.fold(
        (f) => throw Exception(f.message),
        (r) => r,
  );
});