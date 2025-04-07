import 'package:bookmytask/feature/profile/repository/profile_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseProfileRepository implements ProfileRepository {
  final Ref ref;

  SupabaseProfileRepository(
      this.ref,
      this.supabase
      );

  final SupabaseClient supabase;


}




