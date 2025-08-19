import 'package:bookmytask/feature/task/models/slot_availability_model.dart';
import 'package:bookmytask/feature/task/repositories/task_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final slotAvailabilityProvider = FutureProvider.family<SlotAvailabilityResponse?, Map<String, dynamic>>((ref, params) async {
  final taskRepository = ref.read(taskRepositoryProvider);
  
  final pincode = params['pincode'] as String;
  final date = params['date'] as String;
  final serviceIds = params['service_ids'] as List<int>;
  final timezone = params['timezone'] as String;
  
  final result = await taskRepository.getTaskmanAvailability(
    pincode: pincode,
    date: date,
    serviceIds: serviceIds,
    timezone: timezone,
  );
  
  return result.fold(
    (failure) => null,
    (success) => success,
  );
}); 