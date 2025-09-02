import 'package:bookmytask/core/exceptions/failure.dart';
import 'package:bookmytask/core/provider/supabase_database_provider.dart';
import 'package:bookmytask/core/services/http/http_service_provider.dart';
import 'package:bookmytask/feature/cart/addons/model/addon_model.dart';
import 'package:bookmytask/feature/cart/addons/repository/supabase_addon_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final addonRepositoryProvider = Provider<AddonRepository>((ref) {
  return SupabaseAddonRepository(ref,
       ref.watch(supabaseDatabaseProvider),
       ref.watch(httpServiceProvider)
  );
});

abstract class AddonRepository {

  Future<Either<Failure, List<AddOnModel>>> getAddonsApi({
    required int serviceId,
  });

 Future<Either<Failure, List<AddOnModel>>> fetchAddons(int serviceId,String userId);


}