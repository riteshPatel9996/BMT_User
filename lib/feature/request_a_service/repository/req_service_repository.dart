import 'package:bookmytask/feature/request_a_service/repository/supabase_req_service.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/exceptions/failure.dart';
import '../../../core/provider/supabase_database_provider.dart';
import '../../../core/provider/supabase_storage_provider.dart';
import '../model/req_service_model.dart';

final reqServiceRepositoryProvider = Provider<RequestServiceRepository>((ref) {
  return SupabaseRequestServiceRepository(
      supabaseDatabase: ref.watch(supabaseDatabaseProvider),
      supabaseStorage: ref.watch(supabaseStorageProvider));
});

abstract class RequestServiceRepository {

  Future<Either<Failure, void>> reqService(RequestServiceModel reqModel);

}