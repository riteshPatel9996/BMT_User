import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:bookmytask/feature/task/repositories/task_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provider to fetch service by ID
final serviceByIdProvider = FutureProvider.family.autoDispose<ServiceModel?, int>((ref, serviceId) async {
  final repository = ref.watch(taskRepositoryProvider);
  
  try {
    final result = await repository.getServiceById(serviceId);
    return result.fold(
      (failure) {
        print('Error fetching service by ID: ${failure.message}');
        return null;
      },
      (service) => service,
    );
  } catch (e) {
    print('Exception fetching service by ID: $e');
    return null;
  }
});

final packageByIdProvider = FutureProvider.family.autoDispose<ServiceModel?, int>((ref, serviceId) async {
  final repository = ref.watch(taskRepositoryProvider);
  
  try {
    final result = await repository.getPackageById(serviceId);
    return result.fold(
      (failure) {
        print('Error fetching package by ID: ${failure.message}');
        return null;
      },
      (package) {
        print('Found package: ${package.name} (ID: ${package.id})');
        return package;
      },
    );
  } catch (e) {
    print('Exception fetching package by ID: $e');
    return null;
  }
});

/// Smart provider that tries service first, then package
/// This determines whether the ID is a service or package and fetches accordingly
final serviceOrPackageByIdProvider = FutureProvider.family.autoDispose<ServiceModel?, int>((ref, serviceId) async {
  final repository = ref.watch(taskRepositoryProvider);
  
  try {
    // First, try to fetch as a service
    final serviceResult = await repository.getServiceById(serviceId);
    
    if (serviceResult.isRight()) {
      final service = serviceResult.getOrElse(() => throw Exception('No service'));
      print('Found service: ${service.name} (ID: ${service.id})');
      return service;
    }
    
    // If service not found, try to fetch as a package
    final packageResult = await repository.getPackageById(serviceId);
    
    if (packageResult.isRight()) {
      final package = packageResult.getOrElse(() => throw Exception('No package'));
      print('Found package: ${package.name} (ID: ${package.id})');
      return package;
    }
    
    print('Neither service nor package found with ID: $serviceId');
    return null;
    
  } catch (e) {
    print('Exception in serviceOrPackageByIdProvider: $e');
    return null;
  }
});