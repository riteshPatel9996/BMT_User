import 'package:bookmytask/feature/request_a_service/service_request_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final serviceRequestRepositoryProvider = Provider<ServiceRequestRepository>(
  (ref) {
    return ServiceRequestRepository();
  },
);

class ServiceRequestRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<void> createServiceRequest(ServiceRequestModel serviceRequest) async {
    try {
      await _supabase.from('service_requests').insert(serviceRequest.toJson());
    } catch (e) {
      rethrow;
    }
  }
}
