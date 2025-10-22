import 'package:bookmytask/feature/request_a_service/repository/req_service_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/exceptions/failure.dart';
import '../model/req_service_model.dart';

class SupabaseRequestServiceRepository implements RequestServiceRepository {
  SupabaseRequestServiceRepository(
      {required this.supabaseDatabase, required this.supabaseStorage});

  final SupabaseClient supabaseDatabase;
  final SupabaseStorageClient supabaseStorage;

  @override
  Future<Either<Failure, void>> reqService(RequestServiceModel reqModel) async {
    try {
      await supabaseDatabase
          .from('service_requests')
          .insert(reqModel.toJson());
      return const Right(null);
    } catch (e) {
      return Left(Failure(e.toString(), 0));
    }
  }
}