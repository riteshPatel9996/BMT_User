import 'package:bookmytask/core/provider/supabase_database_provider.dart';
import 'package:bookmytask/feature/profile/repository/supabase_profile_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/failures/auth_failure.dart';
import '../../user/model/user_model.dart';

final fetchProfileRepositoryProvider = Provider(
  (ref) => SupabaseProfileRepository(ref, ref.watch(supabaseDatabaseProvider)),
);

abstract class ProfileRepository {


}
