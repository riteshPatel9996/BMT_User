import 'package:bookmytask/feature/task/models/inclusion_exclusion_model.dart';
import 'package:bookmytask/feature/task/models/service_paragraph_model.dart';
import 'package:bookmytask/feature/task/repositories/task_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/service_banner_image_model.dart';

final inclusionExclusionProvider =
    FutureProvider.family<List<InclusionExclusionModel>,int>((ref,serviceId) async {
  final result =
      await ref.watch(taskRepositoryProvider).fetchInclusionExclusionList(serviceId);
  return result.fold(
    (failure) => throw Exception(failure.message),
    (data) => data,
  );
});


final bannerImageProvider =
FutureProvider.family<List<ServiceBannerImageModel>, int>((ref, serviceId) async {
  final result =
  await ref.watch(taskRepositoryProvider).fetchServiceBannerImg(serviceId);
  return result.fold(
        (failure) => throw Exception(failure.message),
        (data) => data,
  );
});

final serviceParagraphProvider =
FutureProvider.family<List<ServiceParagraphModel>, int>((ref, serviceId) async {
  final result =
  await ref.watch(taskRepositoryProvider).fetchServiceParagraph(serviceId);
  return result.fold(
        (failure) => throw Exception(failure.message),
        (data) => data,
  );
});
